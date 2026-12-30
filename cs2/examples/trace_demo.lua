local group = ui.create("Trace demo", "sliders")
local enabled = group:switch("Trace every second", true)
local tint = group:color_picker("Color", color(255, 255, 255))

local result = "no trace yet"
local next_check = 0

local function forward(pitch, yaw)
	local p = math.rad(pitch)
	local y = math.rad(yaw)
	return math.cos(p) * math.cos(y), math.cos(p) * math.sin(y), -math.sin(p)
end

local function run_trace()
	if not trace.Available() then
		result = "trace unavailable"
		return
	end
	local pawn = cs2.entity.GetLocalPlayerPawn()
	if not pawn then
		result = "no local player"
		return
	end
	local ex, ey, ez = pawn:GetEyePosition()
	local pitch, yaw = pawn:GetEyeAngles()
	local fx, fy, fz = forward(pitch, yaw)
	local ray = trace.Ray(ex, ey, ez, ex + fx * 500, ey + fy * 500, ez + fz * 500)
	if ray and ray.ran then
		result = string.format("hit %s  all_solid %s  fraction %.2f", tostring(ray.hit), tostring(ray.all_solid), ray.fraction or 0)
	else
		result = "trace did not run"
	end
end

group:button("Trace now", run_trace)

events.tick:set(function()
	if not enabled:get() then return end
	local now = common.time()
	if now < next_check then return end
	next_check = now + 1
	run_trace()
end)

events.render:set(function()
	render.text(15, vector(24, 180, 0), tint:get(), "o", result)
end)
