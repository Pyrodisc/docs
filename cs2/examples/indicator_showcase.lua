-- indicator stack showcase with visibility toggles
local text = indicators.Text("showcase_text", "Indicator showcase", color(255, 140, 107, 255))
local lines = indicators.Lines("showcase_lines", "Line one\nLine two", color(120, 220, 255, 255))
local spin = indicators.Spinner("showcase_spinner", color(255, 210, 120, 255))
text.order = 10
lines.order = 11
spin.order = 12

local ticks = 0
events.tick:set(function()
	ticks = ticks + 1
	if ticks % 90 == 0 then
		text.visible = not text.visible
		spin:set_visible((ticks / 90) % 2 == 0)
	end
end)

events.world_changed:set(function(info)
	print("map is now " .. tostring(info.map))
end)
