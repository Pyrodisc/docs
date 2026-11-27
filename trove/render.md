# render

Screen drawing. Everything that draws only works inside `events.render` callbacks (elsewhere the calls do nothing). Positions are screen pixels as [vector](vector.md) values, the `z` component is ignored. Colors are [color](color.md) values, white when omitted.

## render.screen_size

```lua
render.screen_size() -> vector
```

Size of the game window in pixels (`x` is the width, `y` the height).

## render.world_to_screen

```lua
render.world_to_screen(position) -> vector | nil
```

| Parameter | Type | Description |
|---|---|---|
| `position` | vector | World position. |

Returns the screen position, or `nil` when the point is behind the camera or off screen.

```lua
local p = render.world_to_screen(entity.local_player().position)
```

## render.text_size

```lua
render.text_size(size, text) -> vector
```

Width and height the text takes at the given pixel size.

## render.text

```lua
render.text(size, position, color, flags, text)
```

| Parameter | Type | Description |
|---|---|---|
| `size` | number | Font size in pixels. |
| `position` | vector | Anchor point. |
| `color` | color | Text color. |
| `flags` | string | Any of `c` (center horizontally), `r` (right align), `v` (center vertically), `o` (drop shadow). Use `""` for none. |
| `text` | string | The text. |

## render.line

```lua
render.line(from, to, color, thickness)
```

## render.rect

```lua
render.rect(min, max, color, rounding, thickness)
```

Outline of the rectangle from `min` (top left) to `max` (bottom right).

## render.rect_filled

```lua
render.rect_filled(min, max, color, rounding)
```

## render.circle

```lua
render.circle(center, radius, color, thickness, segments)
```

`segments` 0 picks automatically.

## render.circle_filled

```lua
render.circle_filled(center, radius, color, segments)
```

## render.triangle_filled

```lua
render.triangle_filled(a, b, c, color)
```

## Example

```lua
events.render:set(function()
	for _, p in ipairs(entity.players()) do
		local s = render.world_to_screen(p.position + vector(0, 2, 0))
		if s then
			render.text(14, s, color(255, 255, 255), "co", p.name)
		end
	end
end)
```
