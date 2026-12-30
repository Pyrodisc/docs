-- event log lines, sounds and particles
local played = sounds.PlayFile("beep.wav", 0.5, { loop = false })
print("sound file: " .. tostring(played))
local guid = sounds.PlayEvent("UI.PlayerPing", { position = vector(100, 100, 100), volume = 0.8, max_distance = 500 })
print("sound event: " .. tostring(guid))
print("particles available: " .. tostring(particles.Available()) .. " presets: " .. #particles.Presets())
for i = 1, 3 do
	log.Event("data showcase event log line", { level = "success", dedupe = true, dedupe_ms = 500 })
end

-- a store that lasts over restarts, json and the clipboard
local runs = database.get("runs", 0) + 1
database.set("runs", runs)
local summary = json.encode({ runs = runs, notes = json.array() })
print("data showcase " .. tostring(summary))
local panel = ui.create("Data", "database")
panel:button("Copy as JSON", function()
	local ok, err = clipboard.set(summary)
	print(ok and "copied" or err)
end)
panel:button("Read JSON from the clipboard", function()
	local value
	local text, err = clipboard.get()
	if text then value, err = json.decode(text) end
	print(value ~= nil and "read " .. json.encode(value) or err)
end)
