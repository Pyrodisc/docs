-- Panorama extension showcase: HUD style, toast, popup, native visibility and clean restore.
local ran = false

events.tick:set(function()
	if ran or not panorama.available() then return end
	if not globals.map_name or globals.map_name == "" then return end
	ran = true
	panorama.notify("Panorama showcase active", 4, 3524863)
	panorama.set_style("HudRadar", { opacity = 0.85 })
	panorama.add_class("HudDeathNotice", "showcase-panel")
	local popup_id = 0
	events.tick:set(function()
		popup_id = popup_id + 1
		if popup_id == 180 or not panorama.available() then
			panorama.restore("HudRadar")
			panorama.restore("HudDeathNotice")
			panorama.popup("Panorama showcase", "HUD styles restored", 3, 3524863)
		end
	end)
end)
