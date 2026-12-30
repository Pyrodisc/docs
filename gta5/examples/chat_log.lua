local group = ui.create("Chat log", "sliders")
local enabled = group:switch("Log to file", true)

gta.on("chat_message", function(sender, text)
	if not enabled:get() then return end
	local line = string.format("[%s] %s: %s\n", tostring(common.time()), tostring(sender), tostring(text))
	local old = files.read("chat.log") or ""
	if #old > 1000000 then old = old:sub(-500000) end
	files.write("chat.log", old .. line)
end)

events.shutdown:set(function()
	print("chat log stopped")
end)
