cs2.extend()
local stats = { input_poll = 0, create_move = 0, pre = 0, post = 0, aim_fire = 0, aim_ack = 0, hurt = 0, hits = 0, misses = 0 }
local last_shot = nil
local last_ack = nil
local saved_cmd = nil
local expiry_checked = false
local expiry_ok = nil

local function vec(x, y, z)
  return x and y and z and { x = x, y = y, z = z } or nil
end

events.input_poll:set(function(ctx)
  stats.input_poll = stats.input_poll + 1
  local cmd = ctx:GetCommand()
  if cmd and not saved_cmd then saved_cmd = cmd end
  if cmd then
    local p, y = cmd:GetViewAngles()
    local f, s = cmd:GetMove()
    if (f ~= 0 or s ~= 0) and stats.input_poll % 16 == 0 then
      -- read the parsed command fields; writes are opt-in only
      local _ = string.format("%.1f %.1f %.2f %.2f", p, y, f, s)
    end
  end
  -- example of writing input: hold walk while holding a key
  if input.KeyDown(keys.shift) then
    ctx:PressButton(262144)
  end
end)

events.create_move:set(function(ctx)
  stats.create_move = stats.create_move + 1
  local cmd = ctx:GetCommand()
  if cmd and not expiry_checked and stats.create_move > 10 then
    expiry_checked = true
    local ok = pcall(function() return saved_cmd:GetButtons() end)
    expiry_ok = not ok
  end
end)

events.pre_movement:set(function(ctx)
  stats.pre = stats.pre + 1
  local _ = ctx.cmd
end)

events.post_movement:set(function(ctx)
  stats.post = stats.post + 1
end)

events.aim_fire:set(function(shot)
  stats.aim_fire = stats.aim_fire + 1
  last_shot = string.format("%s %s dmg %.1f hc %.0f%% tick %d seed %d", tostring(shot.source), tostring(shot.target_name), shot.damage or 0, shot.hitchance or 0, shot.tick or 0, shot.seed or 0)
end)

events.aim_ack:set(function(ack)
  stats.aim_ack = stats.aim_ack + 1
  if ack.hit then stats.hits = stats.hits + 1 else stats.misses = stats.misses + 1 end
  last_ack = string.format("%s %s dmg %d hp %d pred %s err %.1f/%.1f", tostring(ack.source), ack.hit and "HIT" or "MISS", ack.damage or 0, ack.health or 0, tostring(ack.predicted_hit), ack.world_error or -1, ack.angular_error or -1)
end)

local function game_event(name)
  events[name]:set(function(e)
    if name == "player_hurt" then stats.hurt = stats.hurt + 1 end
  end)
end
game_event("player_hurt")
game_event("player_death")
game_event("weapon_fire")
game_event("bullet_impact")
game_event("round_start")
game_event("round_end")
game_event("bomb_planted")
game_event("bomb_defused")

events.override_view:set(function(ctx)
  local p, y, r = ctx:GetAngles()
  local ox, oy, oz = ctx:GetOrigin()
  local _ = string.format("%.1f %.1f %.0f %.0f %.0f", p, y, ox, oy, oz)
end)

events.override_viewmodel:set(function(ctx)
  local ox, oy, oz = ctx:GetOffsets()
  local _ = string.format("%.2f %.2f %.2f", ox, oy, oz)
end)

events.display_mode_changed:set(function(e)
  local _ = string.format("%.0fx%.0f", e.width, e.height)
end)

events.render:set(function()
  local w, h = render.screen_size()
  local pos = vec(24, 120, 0)
  local lines = {
    string.format("hooks poll %d move %d pre %d post %d", stats.input_poll, stats.create_move, stats.pre, stats.post),
    string.format("aim fire %d ack %d hits %d misses %d", stats.aim_fire, stats.aim_ack, stats.hits, stats.misses),
    string.format("hurt %d expiry %s", stats.hurt, tostring(expiry_ok)),
    last_shot or "no shot yet",
    last_ack or "no ack yet",
  }
  local sim_line = nil
  local ok = pcall(function()
    local p = simulation.Player()
    if not p then return end
    local wpn = simulation.Weapon()
    local mv = simulation.Movement(p)
    local ox, oy, oz = p:GetOrigin()
    local st = mv:Step(1, 0, 0, false, false, 2, false)
    local g = simulation.Grenade("he", vec(ox, oy, oz + 40), vec(120, 0, -60))
    local gr = g:Simulate()
    local dmg = 0
    if gr.ran then dmg = simulation.GrenadeDamage("he", vec(gr.detonation_x, gr.detonation_y, gr.detonation_z), vec(ox, oy, oz + 36), nil) end
    sim_line = string.format("sim p %.0f/%.0f/%.0f dmg %.0f bounce %s weapon %s", st.x, st.y, st.z, dmg, tostring(gr.bounces), tostring(wpn and wpn.name))
  end)
  if sim_line then lines[#lines + 1] = sim_line end
  local ok2, trace_line = pcall(function()
    local p = simulation.Player()
    if not p then return "trace no local" end
    local ox, oy, oz = p:GetOrigin()
    local ex, ey, ez = p:GetEyePosition()
    local f = trace.Filter()
    f:SetIgnoreEntity(p:GetId())
    local ray = trace.Ray(vec(ex, ey, ez), vec(ex + 200, ey, ez), f)
    local bullet = trace.Bullet(vec(ex, ey, ez), vec(ex + 400, ey, ez), { damage = 100, penetration = 2 })
    local sphere = trace.IntersectSphere(vec(0, 0, 0), vec(100, 0, 0), vec(50, 0, 0), 10)
    local cap = trace.IntersectCapsule(vec(0, 0, 0), vec(100, 0, 0), vec(40, -20, 0), vec(40, 20, 0), 5)
    return string.format("trace hit %s bul %d sh %s cap %s nav %s", tostring(ray and ray.hit), bullet and bullet.count or 0, tostring(sphere and sphere.hit), tostring(cap and cap.hit), tostring(nav.IsLoaded()))
  end)
  if trace_line then lines[#lines + 1] = trace_line end
  local rs = ragebot.GetState()
  local qp = ragebot.GetQuickPeek()
  lines[#lines + 1] = string.format("rage tgt %s aa %s/%s qp %s", tostring(rs.target_name), tostring(rs.aa_enabled), tostring(rs.aa_active), tostring(qp and qp.active))
  for i = 1, #lines do
    render.text(13, vec(pos.x, pos.y + (i - 1) * 16, 0), color(240, 240, 240, 230), "o", lines[i])
  end
end)
