local group = ui.create("Chat logger", "sliders")
local whispers_only = group:switch("Whispers only", false)

local function stamp()
	return string.format("%.0f", common.time())
end

events.chat_message:set(function(m)
	if whispers_only:get() and not m.whisper then return end
	local line = string.format("[%s] [%s] %s: %s\n", stamp(), m.channel or "", m.sender or "", m.text or "")
	local old = files.read("chat.log") or ""
	if #old > 1000000 then old = old:sub(-500000) end
	files.write("chat.log", old .. line)
end)

events.shutdown:set(function()
	print("chat logger stopped")
end)
