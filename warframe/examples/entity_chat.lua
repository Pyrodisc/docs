events.chat_message:set(function(msg)
	print(msg.kind, msg.text)
end)

events.render:set(function()
	for _, e in ipairs(entity.all()) do
		local p = e.position:to_screen()
		if p then render.text(14, p, color(255, 220, 180), "c", e.name) end
	end
end)
