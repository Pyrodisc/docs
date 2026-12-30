-- map change, shutdown and own events
cs2.extend()

-- every script that listens for "hello" gets it on the next frame, this one too
events.custom("hello"):set(function(e)
	print("hello from " .. e.from)
end)
events.fire("hello", { from = "events_showcase" })

events.world_changed:set(function(info)
	print("world changed map=" .. tostring(info.map) .. " prev=" .. tostring(info.previous_map) .. " rev=" .. tostring(info.revision))
end)

events.shutdown:set(function()
	print("events_showcase shutdown")
end)
print("events_showcase loaded")
