-- CS2 status panel example for the Pyrodisc engine Lua runtime.
events.render:set(function()
	local local_pawn = cs2.entity.GetLocalPlayerPawn()
	if not local_pawn then return end
	local rules = cs2.entity.GetGameRules()
	local screen = render.screen_size()
	local x = screen.x - 300
	local y = 100
	render.text(14, vector(x, y), color(255, 255, 255, 230), "l", string.format("%.0f u/s  clip %d", local_pawn.speed, local_pawn.clip))
	y = y + 18
	if rules.valid then
		render.text(13, vector(x, y), color(200, 210, 230, 220), "l", string.format("round %d  %.0f s  T %d / CT %d", rules.total_rounds, rules.time_left, rules.alive_t, rules.alive_ct))
		y = y + 18
	end
	if rules.c4_ticking then
		render.text(14, vector(x, y), color(235, 90, 90, 240), "l", string.format("C4 site %d  %.1f s", rules.c4_site + 1, rules.c4_time_left))
		y = y + 18
	end
	for _, p in ipairs(cs2.entity.IteratePlayers()) do
		if p.enemy and p.alive and p:IsValid() then
			render.text(12, vector(x, y), color(230, 140, 140, 230), "l", string.format("%s  %d hp  %.0fm", p.name, p:GetHealth(), p.distance))
			y = y + 15
		end
	end
end)
