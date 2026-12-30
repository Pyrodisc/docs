-- CS2 player probe example: logs local state and nearby players once per second.
local last = 0

events.tick:set(function()
	local now = common.time()
	if now - last < 1 then return end
	last = now
	local me = cs2.entity.GetLocalPlayerPawn()
	if not me then return end
	local w = me:GetActiveWeapon()
	print(string.format("[probe] local=%s hp=%d armor=%d team=%d weapon=%s clip=%d", me.name, me:GetHealth(), me.armor, me:GetTeam(), w and w.name or "-", w and w.clip or 0))
	for _, p in ipairs(cs2.entity.IteratePlayers()) do
		if p.enemy and p.alive then
			print(string.format("[probe] enemy=%s hp=%d dist=%.0f pos=%.0f,%.0f,%.0f", p.name, p:GetHealth(), p.distance, p.x, p.y, p.z))
		end
	end
	local stats = cs2.events.Stats()
	print(string.format("[probe] kills=%d hits=%d damage=%d rounds=%d", stats.kills, stats.hits, stats.damage_dealt, stats.rounds))
end)
