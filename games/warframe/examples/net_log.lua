events.net_recv:set(function(msg)
	print(msg.kind, msg.id, msg.name)
end)
