print("warframe", game.info().dll_version, "player present:", game.player().present)
local player = game.player()
if player.has_pos then
	print(string.format("pos %.1f, %.1f, %.1f", player.x, player.y, player.z))
end
