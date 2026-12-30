-- HUD window example: visibility, opacity, title, a status line and a config button.
local names = { "players", "bomb", "grenades", "events", "drops", "spectators", "economy", "status", "debug" }

local group = ui.create("HUD windows", "window")
local window = group:combo("Window", names, 4)
local show = group:switch("Show window", true)
local opacity = group:slider("Opacity %", 10, 100, 60, true)
local title = group:switch("Show title", true)

local function window_name()
	return names[window:get()]
end

group:button("Apply window", function()
	local name = window_name()
	cs2.hud.SetOpen(name, show:get())
	cs2.hud.Set(name, "opacity", opacity:get())
	cs2.hud.Set(name, "title", title:get())
	common.notify("Applied " .. name, "success")
end)

group:button("Save HUD config", function()
	if cs2.config.Save("script_hud") then common.notify("Saved script_hud", "success") end
end)

events.render:set(function()
	local text = cs2.status.Format()
	local screen = render.screen_size()
	render.text(11, vector(screen.x * 0.5, screen.y - 24), color(220, 224, 235, 220), "c", (text:gsub("\n", "  |  ")))
end)
