events.tick:set(function()
	if common.key_pressed(keys.f8) then
		game.cast(1)
		game.teleport(game.player().x + 5, game.player().y, game.player().z)
		print("aim ticks", game.features().aim_ticks)
	end
end)
