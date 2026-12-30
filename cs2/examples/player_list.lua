local group = ui.create("Player list", "eye")
local enabled = group:switch("Show players", true)
local range = group:slider("Max distance", 10, 2000, 500, "%d")
local tint = group:color_picker("Color", color(255, 255, 255))

events.render:set(function()
	if not enabled:get() then return end
	local max = range:get()
	local y = 120
	render.text(15, vector(24, y, 0), tint:get(), "o", "players within " .. max)
	y = y + 20
	for _, p in ipairs(cs2.entity.IteratePlayers()) do
		if not p["local"] and p.distance and p.distance <= max then
			render.text(14, vector(24, y, 0), tint:get(), "o", string.format("%s  %d hp  %.0f m", p.name, p.health or 0, p.distance))
			y = y + 18
		end
	end
end)
