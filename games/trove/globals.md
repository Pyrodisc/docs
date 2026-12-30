# globals

Standard Lua 5.1 base functions with these changes.

## print

```lua
print(...)
```

Writes its arguments, separated by tabs, to the script's log (Lua console and the script's page). Values go through `tostring`.

```lua
print("hp", entity.local_player().health)
```

## require

```lua
require(name) -> any
```

| Parameter | Type | Description |
|---|---|---|
| `name` | string | Module name. `.` separates folders: `"lib.util"` loads `lib/util.lua` from the scripts folder. |

Runs the module once and caches what it returns (`true` if it returns nothing). Names cannot leave the scripts folder. Raises an error if the module is missing.

```lua
local util = require("util")
print(util.twice(4))
```

## load / loadstring

```lua
loadstring(source, chunkname) -> function | nil, error
load(source_or_reader, chunkname) -> function | nil, error
```

Compile Lua source. Both return `nil, "bytecode is not allowed"` when the string starts with the bytecode marker. `load` also accepts a reader function that returns pieces of the source.

## Removed

`dofile`, `loadfile`, `string.dump`, `io`, `os`, `debug`, `package` and `ffi` do not exist.

## xpcall

`xpcall(f, handler, ...)` passes the extra arguments to `f`.
