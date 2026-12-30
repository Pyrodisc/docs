local group = ui.create("Command box", "sliders")
local line = group:input("Command", "status")

group:label(string.format("%d commands available", #game.commands()))

group:button("Run", function()
	local text = line:get()
	if text == "" then return end
	if not game.run_command(text) then
		common.notify("Unknown command: " .. text, "error")
	end
end)

group:button("Print command names", function()
	print(table.concat(game.commands(), " "))
end)
