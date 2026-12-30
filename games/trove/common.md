# common

## common.time

```lua
common.time() -> number
```

Seconds since the system started, with millisecond resolution.

## common.frame

```lua
common.frame() -> number
```

Number of ticks since the scripting system started.

## common.key_down

```lua
common.key_down(key) -> boolean
```

| Parameter | Type | Description |
|---|---|---|
| `key` | number | Virtual key code. Use the `keys` table. |

`false` while the game window is not focused.

## common.key_pressed

```lua
common.key_pressed(key) -> boolean
```

`true` only on the tick the key went down.

## common.log

```lua
common.log(...)
```

Same as `print`.

## common.notify

```lua
common.notify(text, kind)
```

Shows a toast in the menu overlay. `kind` is `"info"` (default), `"success"` or `"error"`.

## common.cursor

```lua
common.cursor() -> vector
```

Mouse position in screen pixels.

## common.menu_open

```lua
common.menu_open() -> boolean
```

## keys

A table of virtual key codes: `keys.a` to `keys.z`, `keys.n0` to `keys.n9`, `keys.numpad0` to `keys.numpad9`, `keys.f1` to `keys.f12`, `keys.mouse1` to `keys.mouse5`, `keys.shift`, `keys.ctrl`, `keys.alt`, `keys.space`, `keys.enter`, `keys.escape`, `keys.tab`, `keys.backspace`, `keys.left`, `keys.up`, `keys.right`, `keys.down`, `keys.home`, `keys["end"]`, `keys.insert`, `keys.delete`, `keys.pageup`, `keys.pagedown` and a few more. Raw numbers work too.

## Example

```lua
events.tick:set(function()
	if common.key_pressed(keys.f7) then
		common.notify("F7 pressed", "success")
	end
end)
```
