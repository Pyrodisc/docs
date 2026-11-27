local group = ui.create("Player names", "eye")
local enabled = group:switch("Enabled", true)
local range = group:slider("Max distance", 10, 300, 120, "%d")
local tint = group:color_picker("Color", color(255, 255, 255))
local show_dist = group:switch("Show distance", true)

events.render:set(function()
	if not enabled:get() then return end
	local me = entity.local_player()
	if not me then return end
	local max = range:get()
	for _, p in ipairs(entity.players()) do
		if not p.is_local then
			local d = p.position:dist(me.position)
			if d <= max then
				local s = render.world_to_screen(p.position + vector(0, 2.2, 0))
				if s then
					local label = p.name
					if show_dist:get() then label = label .. string.format(" [%dm]", d) end
					render.text(14, s, tint:get(), "co", label)
				end
			end
		end
	end
end)
