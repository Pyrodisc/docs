local group = ui.create("World watch", "eye")
local enabled = group:switch("Show counts", true)
local spawned = 0
local despawned = 0

events.entity_spawned:set(function(e)
	spawned = spawned + 1
end)

events.entity_despawned:set(function(e)
	despawned = despawned + 1
end)

events.world_changed:set(function()
	spawned = 0
	despawned = 0
	print("world changed")
end)

events.render:set(function()
	if not enabled:get() then return end
	local text = string.format("entities %d  players %d  spawned %d  despawned %d", #entity.all(), #entity.players(), spawned, despawned)
	render.text(15, vector(20, 20, 0), color(255, 255, 255), "o", text)
end)
