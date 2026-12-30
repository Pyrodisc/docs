local group = ui.create("Status panel", "sliders")
local enabled = group:switch("Show status", true)
local tint = group:color_picker("Color", color(255, 255, 255))

events.render:set(function()
	if not enabled:get() then return end
	local lines = {}
	local player = game.player()
	if player.present then
		if player.vitals_available then
			lines[#lines + 1] = string.format("health %d/%d  shield %d/%d  energy %d/%d", player.health or 0, player.max_health or 0, player.shield or 0, player.max_shield or 0, player.energy or 0, player.max_energy or 0)
		else
			lines[#lines + 1] = "player present, vitals unavailable"
		end
		if player.has_pos then
			lines[#lines + 1] = string.format("position %.1f %.1f %.1f", player.x, player.y, player.z)
		end
	end
	local world = game.world()
	lines[#lines + 1] = string.format("entities %d  players %d", world.entity_count or 0, world.player_count or 0)
	local mission = game.mission()
	lines[#lines + 1] = string.format("mission %s  regions %d", tostring(mission.state), mission.active_regions or 0)
	for i, line in ipairs(lines) do
		render.text(16, vector(24, 24 + (i - 1) * 22, 0), tint:get(), "o", line)
	end
end)
