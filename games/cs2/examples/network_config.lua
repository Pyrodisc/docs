-- Network module stats, config export and game command example.
local group = ui.create("Network and config", "network")
local config_name = group:input("Config name", "scripted")
local command = group:input("Game command", "status")

group:button("Run command", function()
	local ok, out = cs2.commands.Execute(command:get())
	common.notify(ok and (out ~= "" and out:sub(1, 64) or "command ran") or "unknown command", ok and "success" or "error")
end)

group:button("Save config", function()
	common.notify(cs2.config.Save(config_name:get()) and "Config saved" or "Config save failed", "success")
end)

group:button("Export config to file data", function()
	local text = cs2.config.Export(config_name:get())
	if not text then common.notify("Config export failed", "error"); return end
	files.write(config_name:get() .. ".cfg", text)
	common.notify("Exported to scripts/data", "success")
end)

local last = 0
events.tick:set(function()
	local now = common.time()
	if now - last < 5 then return end
	last = now
	local net = cs2.network.Stats()
	local summary = cs2.status.Summary()
	print(string.format("[net] hooks=%s send=%d transmit=%d observed=%d captured=%d",
		tostring(net.installed), net.send_calls, net.transmit_calls, net.observed, net.sent + net.received))
	print(string.format("[status] patterns=%d/%d failed=%d config=%s lineups=%d",
		summary.patterns_resolved, summary.patterns_total, summary.patterns_failed,
		cs2.config.Active(), cs2.lineup.Count()))
end)
