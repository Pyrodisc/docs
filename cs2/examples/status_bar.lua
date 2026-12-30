local group = ui.create("Status bar", "sliders")
local enabled = group:switch("Show status", true)
local tint = group:color_picker("Color", color(255, 255, 255))

events.render:set(function()
	if not enabled:get() then return end
	local lines = {}
	lines[#lines + 1] = "map " .. tostring(globals.map_name or "?")
	local pawn = cs2.entity.GetLocalPlayerPawn()
	if pawn then
		lines[#lines + 1] = string.format("health %d  armor %d  team %d", pawn.health or 0, pawn.armor or 0, pawn.team or 0)
	end
	local rules = cs2.entity.GetGameRules()
	if rules and rules.valid then
		lines[#lines + 1] = string.format("round %d  %.0f s  T %d  CT %d", rules.total_rounds or 0, rules.time_left or 0, rules.alive_t or 0, rules.alive_ct or 0)
		if rules.c4_ticking then
			lines[#lines + 1] = string.format("C4 site %d  %.1f s", (rules.c4_site or 0) + 1, rules.c4_time_left or 0)
		end
	end
	for i, line in ipairs(lines) do
		render.text(16, vector(24, 24 + (i - 1) * 22, 0), tint:get(), "o", line)
	end
end)
