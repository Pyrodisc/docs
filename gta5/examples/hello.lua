local group = ui.create("Hello", "sliders")
local enabled = group:switch("Show greeting", true)

gta.run(function()
	while true do
		if enabled:get() then
			local me = gta.self()
			if me then
				gta.notify("Hello " .. tostring(me.name) .. ", health " .. tostring(me.health))
			end
		end
		gta.yield(30000)
	end
end)
