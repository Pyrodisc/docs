local group = ui.create("Stats reader", "sliders")
local name = group:input("Stat name", "")
local kind = group:combo("Kind", { "int", "float", "bool" }, 1)

group:button("Read stat", function()
	local key = name:get()
	if key == "" then
		common.notify("Enter a stat name", "error")
		return
	end
	local index = kind:get()
	gta.run(function()
		local value
		if index == 1 then
			value = gta.stats.get_int(key)
		elseif index == 2 then
			value = gta.stats.get_float(key)
		else
			value = gta.stats.get_bool(key)
		end
		if value == nil then
			print(key .. " not found")
		else
			print(key .. " = " .. tostring(value))
			gta.notify(key .. " = " .. tostring(value), "Stats reader")
		end
	end)
end)
