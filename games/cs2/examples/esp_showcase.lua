-- script ESP layers and indicator stack showcase
cs2.extend()
local avatar = render.LoadImageRGBA(2, 2, string.char(120, 200, 255, 255, 40, 80, 200, 255, 40, 80, 200, 255, 120, 200, 255, 255))

local name_layer = esp.AddText("Script name", function(e, ctx)
	local tag = ctx.preview and "[preview] " or ""
	return tag .. "[" .. e:GetPlayerName() .. "]", color(120, 220, 255, 255)
end, { id = "name", targets = "enemies", order = 100 })

local hp_bar = esp.AddBar("Script health", function(e, ctx)
	return { fraction = math.max(0, math.min(1, e.health / math.max(1, e.max_health))), text = tostring(e.health) .. " hp", color = color(255, 140, 107, 255) }
end, { id = "health", targets = "all", order = 90 })

local badge = esp.AddItem("Script badge", function(e, ctx)
	return { image = avatar, text = "S", size = 16, color = color(255, 255, 255, 255) }
end, { id = "badge", targets = "all", order = 110 })

name_layer:set_visible(true)
hp_bar:set_visible(true)
badge:set_visible(true)

local ind_text = indicators.Text("script_state", "Script ESP active", color(120, 220, 255, 255))
local ind_lines = indicators.Lines("script_lines", { "Script indicator stack", "Lines and spinner" }, color(255, 210, 120, 255))
local ind_spin = indicators.Spinner("script_spin", color(255, 255, 255, 255))
local ind_icon = indicators.Icon("script_icon", avatar, color(255, 255, 255, 255))
ind_text.order = 50
ind_lines.order = 51
ind_spin.order = 52
ind_icon.order = 53
ind_spin:set_spinner_speed(1.5)

local frame = 0
events.tick:set(function()
	frame = frame + 1
	if frame % 120 == 0 then
		ind_text.visible = frame % 240 == 0
		ind_lines.text = { "frame " .. frame, "esp layers: 3" }
	end
end)

print("esp_showcase loaded")
