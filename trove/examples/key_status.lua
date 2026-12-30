local group = ui.create("Key status", "sliders")
local enabled = group:switch("Show keys", true)
local tint = group:color_picker("Color", color(255, 255, 255))

local watches = {
	{ "W", keys.w },
	{ "A", keys.a },
	{ "S", keys.s },
	{ "D", keys.d },
	{ "Shift", keys.shift },
	{ "Space", keys.space },
}

events.render:set(function()
	if not enabled:get() then return end
	local screen = render.screen_size()
	local x = screen.x * 0.5
	local y = screen.y - 140
	for i, w in ipairs(watches) do
		local down = common.key_down(w[2])
		local c = down and tint:get() or color(120, 120, 120)
		render.text(18, vector(x + (i - 3.5) * 72, y, 0), c, "co", w[1])
	end
end)
