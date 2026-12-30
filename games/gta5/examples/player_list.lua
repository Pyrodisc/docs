local group = ui.create("Player list", "eye")
local enabled = group:switch("Show players", true)
local range = group:slider("Max distance", 10, 500, 150, "%d")
local tint = group:color_picker("Color", color(255, 255, 255))
local rows = {}

gta.run(function()
	while true do
		local me = gta.self()
		local players = gta.players()
		local next_rows = {}
		for _, player in ipairs(players or {}) do
			local d = 0
			if me and me.position and player.position then
				d = me.position:dist(player.position)
			end
			next_rows[#next_rows + 1] = { name = tostring(player.name), health = player.health or 0, distance = d, local_player = player.is_local }
		end
		rows = next_rows
		gta.yield(1000)
	end
end)

events.render:set(function()
	if not enabled:get() then return end
	local max = range:get()
	local y = 40
	render.text(16, vector(24, y, 0), tint:get(), "o", "players within " .. max)
	y = y + 22
	for _, row in ipairs(rows) do
		if not row.local_player and row.distance <= max then
			render.text(14, vector(24, y, 0), tint:get(), "o", string.format("%s  %d hp  %.0f m", row.name, row.health, row.distance))
			y = y + 18
		end
	end
end)
