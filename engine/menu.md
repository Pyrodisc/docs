# menu

Read and write the settings of the menu (the same ones hotkeys can be bound to).

## menu.ids

```lua
menu.ids() -> table
```

List of every setting id that can be read and written.

## menu.get

```lua
menu.get(id) -> boolean | number | nil
```

Returns a boolean for switches, a number for sliders and combos, `nil` for an unknown id.

## menu.set

```lua
menu.set(id, value) -> boolean
```

Sets a setting like the menu does. Pass a boolean for switches and a number for the others. Returns `false` for an unknown id.

## Example

```lua
local ids = menu.ids()
print(#ids, "settings")
for i = 1, math.min(#ids, 10) do print(ids[i], menu.get(ids[i])) end
```
