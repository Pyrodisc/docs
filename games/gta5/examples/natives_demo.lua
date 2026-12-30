local group = ui.create("Natives demo", "sliders")

group:button("Show local ped", function()
	gta.run(function()
		local ped = gta.natives.PLAYER.PLAYER_PED_ID()
		local pos = gta.natives.ENTITY.GET_ENTITY_COORDS(ped, true)
		if pos then
			gta.notify(string.format("ped %d at %.1f, %.1f, %.1f", ped, pos.x, pos.y, pos.z), "Natives demo", "success")
		else
			gta.notify("no position", "Natives demo", "error")
		end
	end)
end)

group:button("Resolve native info", function()
	gta.run(function()
		local index, args, ret, _, name = gta.native_info("PLAYER.PLAYER_PED_ID")
		if index then
			gta.notify(string.format("%s  index %s  args %s  ret %s", tostring(name), tostring(index), tostring(args), tostring(ret)), "Natives demo")
		else
			gta.notify("native not found", "Natives demo", "error")
		end
	end)
end)

group:button("Hash a model name", function()
	local hash = gta.joaat("adder")
	common.notify("adder hash " .. tostring(hash), "success")
end)
