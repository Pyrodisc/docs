local group = ui.create("Network counter", "sliders")
local enabled = group:switch("Show overlay", true)
local tint = group:color_picker("Color", color(255, 255, 255))
local names = {}
local total = 0

local function bump(name, key)
	local entry = names[name]
	if not entry then
		entry = { recv = 0, send = 0 }
		names[name] = entry
	end
	entry[key] = entry[key] + 1
	total = total + 1
end

events.net_recv:set(function(e)
	bump(e.name or "?", "recv")
end)

events.net_send:set(function(e)
	bump(e.name or "?", "send")
end, "MovementUpdate")

group:button("Print totals", function()
	for name, entry in pairs(names) do
		print(string.format("%-28s recv %d  send %d", name, entry.recv, entry.send))
	end
	print("total events", total)
end)

events.world_changed:set(function()
	names = {}
	total = 0
end)

events.render:set(function()
	if not enabled:get() then return end
	local y = 30
	render.text(16, vector(20, y, 0), tint:get(), "o", "network events " .. total)
	y = y + 22
	for name, entry in pairs(names) do
		render.text(14, vector(20, y, 0), tint:get(), "o", string.format("%s  r%d s%d", name, entry.recv, entry.send))
		y = y + 18
		if y > 320 then break end
	end
end)
