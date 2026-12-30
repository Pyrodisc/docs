local group = ui.create("Teleport tools", "crosshair")
local offset = group:slider("Forward offset", 1, 50, 5, "%d")

group:button("Save position", function()
	print("save position", tostring(game.save_position()))
end)

group:button("Recall position", function()
	print("recall position", tostring(game.recall_position()))
end)

group:button("Teleport forward", function()
	local player = game.player()
	if not player.has_pos then
		print("no local position")
		return
	end
	local ok = game.teleport(player.x + offset:get(), player.y, player.z)
	print("teleport", tostring(ok))
end)
