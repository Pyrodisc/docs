-- Own values per gun or class: read, write and clear with cs2.weapon_profiles.
local group = ui.create("Weapon profiles", "crosshair")
local weapon = group:input("Gun or class key", "awp")
local setting = group:input("Setting id", "combat_aim_hit_chance")
local value = group:input("Value", "70")

group:button("Apply override", function()
	local ok = cs2.weapon_profiles.Set(weapon:get(), setting:get(), tonumber(value:get()) or 0)
	common.notify(ok and "Override saved" or "Invalid weapon, setting or value", ok and "success" or "error")
end)

group:button("Clear override", function()
	local ok = cs2.weapon_profiles.Clear(weapon:get(), setting:get())
	common.notify(ok and "Override cleared" or "Invalid weapon or setting", ok and "success" or "error")
end)

group:button("Show effective value", function()
	local key = weapon:get()
	local v, source = cs2.weapon_profiles.Get(key, setting:get())
	common.notify(string.format("%s: %s (%s)", tostring(key), tostring(v), tostring(source or "none")), "info")
end)
