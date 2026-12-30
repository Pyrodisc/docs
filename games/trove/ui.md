# ui

Controls are shown on the script's own page inside the Scripts tab (the settings icon in its row), one card per group. Values are saved per script and restored when the script loads again.

## ui.tab

```lua
ui.tab(name, icon)
```

Gives the script its own sidebar entry while it runs, under **Script tabs**, showing the script's groups. `name` is the entry's text. `icon` is a menu icon name, optional (without a known one a terminal icon is shown).

## ui.create

```lua
ui.create(title, icon) -> group
```

| Parameter | Type | Description |
|---|---|---|
| `title` | string | Card title. Creating the same title again returns the same group. |
| `icon` | string, optional | Name of a menu icon, for example `"sliders"`, `"eye"`, `"crosshair"`. Default `"sliders"`. |

```lua
local group = ui.create("My script", "sliders")
```

## group:switch

```lua
group:switch(label, default) -> element
```

Boolean toggle. `element:get()` returns `true` or `false`.

## group:slider

```lua
group:slider(label, min, max, default, format) -> element
```

| Parameter | Type | Description |
|---|---|---|
| `min`, `max` | number | Range. |
| `default` | number | Start value. |
| `format` | string or `true`, optional | `"%d"` makes an integer slider, `"%.2f"` shows two decimals, `true` is the same as `"%d"`. Anything with more than one `%` or another conversion is replaced by `%.1f` (`%d` for integers). |

`element:get()` returns the number.

## group:combo

```lua
group:combo(label, items, default) -> element
```

`items` is a list of strings (up to 64). `default` is a 1-based index or one of the items. `element:get()` returns the 1-based index of the selection.

## group:input

```lua
group:input(label, default) -> element
```

Single line text (up to 255 bytes). `element:get()` returns the string.

## group:color_picker

```lua
group:color_picker(label, default) -> element
```

`default` is a [color](color.md). `element:get()` returns a color.

## group:button

```lua
group:button(label, callback) -> element
```

Runs `callback(element)` on the next tick after a click.

## group:label

```lua
group:label(text) -> element
```

A text row without a control.

## element methods

| Method | Description |
|---|---|
| `element:get()` | Current value (see above). A button returns `true` on the tick after it was pressed. |
| `element:set(value)` | Set the value. Sliders clamp to their range, combos ignore indexes out of range, color takes a [color](color.md). Returns the element. |
| `element:set_callback(fn)` | `fn(element)` runs on the tick after the user changes the control. Not called for `set`. Returns the element. |
| `element:tooltip(text)` | Hover text. Returns the element. |
| `element:label(text)` | Change the label. Saved values stay keyed by the original label. Returns the element. |
| `element:visible(bool)` | Show or hide the row. Returns the element. |
| `element:disabled(bool)` | Dim the row and block input. Returns the element. |

## Example

```lua
local group = ui.create("Demo", "sliders")
local mode = group:combo("Mode", { "Off", "Names", "Boxes" }, "Names")
local tint = group:color_picker("Tint", color(120, 200, 255))
local range = group:slider("Range", 10, 200, 80, "%d")
group:button("Print", function()
	print(mode:get(), range:get(), tint:get().r)
end)
range:tooltip("Maximum distance in blocks")
```
