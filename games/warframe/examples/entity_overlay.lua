local group = ui.create("Entity overlay", "eye")
local enabled = group:switch("Show entities", true)
local range = group:slider("Max distance", 5, 300, 100, "%d")
local tint = group:color_picker("Color", color(255, 255, 255))

events.render:set(function()
	if not enabled:get() then return end
	local local_entity = entity.local_player()
	if not local_entity or not local_entity.position then return end
	local max = range:get()
	for _, e in ipairs(entity.all()) do
		if not e.is_local and e.position then
			local d = e.position:dist(local_entity.position)
			if d <= max then
				local screen = render.world_to_screen(e.position + vector(0, 2, 0))
				if screen then
					local name = e.name or e.entity_name or tostring(e.id)
					render.text(14, screen, tint:get(), "co", string.format("%s [%dm]", name, d))
				end
			end
		end
	end
end)
