# Natives

- `gta.natives.NAME(...)` or `gta.natives.NAMESPACE.NAME(...)`: waiting call (job only).
- `gta.native(name, ...)`: the same by name string; `name` may be `"NAME"`, `"NS.NAME"` or the documented hash as a
  hex string. Names ignore case.
- `gta.native_async(callback, name, ...)`: callback form (`callback` may be `nil` to fire and forget).
- `gta.native_info(name) -> index, args, ret, hash, name` or `nil`: the signature the library uses.

Each native's argument and return types come from the game's native table (6720 natives), so numbers
are converted to the right type:

| Signature | Lua argument | After the call |
| --- | --- | --- |
| `int`, entity handles (`Ped`, `Vehicle`, ...) | number (a boolean counts as 0/1) | |
| `float` | number | |
| `BOOL` | boolean or number | |
| `Hash` | number, or a string that is hashed with joaat | |
| `const char*` | string or nil | |
| `int*`, `Any*`, handle pointers | nil (0), a number, or a table of 1 to 64 numbers | returned |
| `BOOL*` | nil or a boolean | returned |
| `float*` | nil or a number | returned |
| `Vector3*` | nil or a vector | returned |
| `char*` (out buffer) | nil or a string (at most 511 chars) | returned |

Results: the native's return value first (none for `void`), then one value per pointer argument, in
argument order. A pointer argument given as a table returns a new table of the same length (the
script-event and data-struct pattern: `gta.buffer(n)` makes a table of `n` zeros). Slot values come
back as 32-bit signed numbers unless the upper half is used. `Vector3` returns are `vector` objects.
A string return is `nil` for a null pointer.

```lua
gta.run(function()
	local ped = gta.natives.PLAYER.PLAYER_PED_ID()
	local found, z = gta.natives.MISC.GET_GROUND_Z_FOR_3D_COORD(100, 200, 1000, nil, false, false)
	local pos = gta.natives.ENTITY.GET_ENTITY_COORDS(ped, true)
	local model = gta.joaat("adder")
	gta.natives.STREAMING.REQUEST_MODEL(model)
	while not gta.natives.STREAMING.HAS_MODEL_LOADED(model) do gta.yield() end
end)
```

Natives that need a script context of their own (e.g. a few `NETWORK` natives) behave as they do from
the menu's own script jobs. Lua numbers are doubles, so 64-bit values (`Any` pointers returned as `p`)
lose precision above 2^53.
