cs2.extend()

local group = ui.create("Aim stats", "crosshair")
local enabled = group:switch("Show stats", true)
local tint = group:color_picker("Color", color(255, 255, 255))

local shots = 0
local hits = 0
local misses = 0
local last = "no shots yet"

events.aim_fire:set(function(shot)
	shots = shots + 1
	last = string.format("%s on %s  %.0f dmg  %.0f%%", tostring(shot.source), tostring(shot.target_name or "?"), shot.damage or 0, shot.hitchance or 0)
end)

events.aim_ack:set(function(ack)
	if ack.hit then
		hits = hits + 1
	else
		misses = misses + 1
	end
end)

group:button("Reset", function()
	shots, hits, misses = 0, 0, 0
	last = "no shots yet"
end)

events.render:set(function()
	if not enabled:get() then return end
	render.text(15, vector(24, 210, 0), tint:get(), "o", string.format("shots %d  hits %d  misses %d", shots, hits, misses))
	render.text(14, vector(24, 232, 0), tint:get(), "o", last)
end)
