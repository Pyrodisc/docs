# color

RGBA color with integer fields `r`, `g`, `b`, `a` in 0 to 255. Values are rounded and clamped.

## color / color.new

```lua
color(r, g, b, a) -> color
```

`a` defaults to 255.

## color.hex

```lua
color.hex("#RRGGBB") -> color
color.hex("#RRGGBBAA") -> color
```

The `#` is optional. Raises an error on a malformed string.

## color.hsv

```lua
color.hsv(h, s, v, a) -> color
```

`h`, `s`, `v` are 0 to 1 (`h` wraps around). `a` is 0 to 255, default 255.

## color.is

```lua
color.is(value) -> boolean
```

## Methods

| Method | Returns |
|---|---|
| `c:unpack()` | `r, g, b, a` |
| `c:alpha(a)` | copy with another alpha |
| `c:lerp(other, t)` | blend of the two colors |

`==` compares all four channels.

## Example

```lua
local red = color.hex("#FF0000")
local half = red:alpha(128)
local mix = red:lerp(color(0, 0, 255), 0.5)
```
