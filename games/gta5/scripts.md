# Script globals, scripts and players

## Script globals and locals

The same slot math as Debug > Globals / Locals, including the stack and global block bounds.

- `gta.global(index) -> var`
- `gta.script_local(script, index) -> var`; `script` is a name (`"freemode"`) or a joaat hash.
- `var:at(offset)`: `index + offset`. `var:at(offset, size)`: `index + 1 + offset * size` (array
  element), both return a new var.
- `var:get_int()`, `get_int64`, `get_float`, `get_bool`, `get_string`, `get_vector` (alias
  `get_vector3`): waiting calls; `nil` when the slot is out of reach (block not loaded, script not
  running).
- `var:set_int(v)`, `set_int64`, `set_float`, `set_bool`, `set_string`, `set_vector(vec)` or
  `set_vector(x, y, z)`: queued writes, return the var. A write to an unreachable slot is dropped.
- `var:get(type, callback)`, `var:set(type, ...)` with `type` one of `int`, `int64`, `float`, `bool`,
  `string`, `vector`.
- Getters take an optional trailing callback.

```lua
local tunables = gta.global(262145)
tunables:at(1):get_int(function(v) print("tunable 1:", v) end)
```

## Scripts

- `gta.script_running(name_or_hash, callback?) -> bool`

## Players

- `gta.players(callback?) -> { player, ... }`: every player the menu tracks in the online session
  (outside a session the list can be empty; use `gta.self`).
- `gta.player(id, callback?) -> player` or `nil`
- `gta.self(callback?) -> player`: the local player (works in Story Mode).

A player is a table: `id`, `name`, `is_local`, `is_host`, `ped` (0 if the ped does not exist),
`vehicle` (0 if not in one), `position` (vector), `heading`, `health`, `rid`, `rank`, `money`,
`latency` (milliseconds), `is_modder`. It is a snapshot from the moment the call ran. IP addresses
and other network addresses are never exposed to scripts.
