local group = ui.create("Chat alert", "sliders")
local word = group:input("Watch for", "trade")
local popup = group:switch("Notify", true)

events.chat_message:set(function(m)
	local needle = word:get()
	if needle == "" then return end
	local text = m.text or ""
	if text:lower():find(needle:lower(), 1, true) then
		local line = string.format("%s: %s", m.sender or "?", text)
		print("[alert] " .. line)
		if popup:get() then common.notify(line, "info") end
	end
end)
