print("hello from lua")

local group = ui.create("Hello", "sliders")
local enabled = group:switch("Show text", true)
local size = group:slider("Size", 10, 40, 18, "%d")

events.render:set(function()
	if not enabled:get() then return end
	local screen = render.screen_size()
	render.text(size:get(), vector(screen.x * 0.5, 40, 0), color(255, 255, 255), "co", "hello from lua")
end)
