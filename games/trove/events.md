# events

Register a function for something that happens in the game. Every event is an object in the `events` table with two methods.

## events.NAME:set

```lua
events.NAME:set(callback, filter)
```

| Parameter | Type | Description |
|---|---|---|
| `callback` | function | Called with the event's arguments. |
| `filter` | string, optional | `net_recv` and `net_send` only: call back for this NetEvent name only. |

Setting the same function twice only updates its filter. A callback that throws writes the error to the log and the script is unloaded.

## events.NAME:unset

```lua
events.NAME:unset(callback)
```

Removes a callback.

## Event list

| Name | Arguments | Fires |
|---|---|---|
| `render` | none | Once per frame, inside the ImGui frame. The only place [render](../../engine/render.md) draws. |
| `tick` | none | Once per frame, before `render`. Use it for logic. |
| `shutdown` | none | When the script is unloaded or the game closes. |
| `world_changed` | none | When the entity state is cleared (a new world). |
| `entity_spawned` | `{id, prefab, x, y, z}` | An entity appeared. `prefab` and the position are missing when the server did not send them. |
| `entity_despawned` | `{id}` | An entity left. |
| `chat_message` | `{sender, text, channel, recipient, whisper, color}` | A chat line arrived (`whisper` is a boolean). |
| `net_recv` | `{name, entity, session_key, dir, ok, params}` | A NetEvent arrived from the server. |
| `net_send` | `{name, entity, session_key, dir, ok, params, drop}` | The game is about to send a NetEvent. The script may edit it, see [Editing outgoing events](#editing-outgoing-events). |

### Net event payload

| Field | Type | Description |
|---|---|---|
| `name` | string | NetEvent name, for example `"MovementUpdate"`. |
| `entity` | number | Entity id the event belongs to. |
| `session_key` | number | Session key of the event. |
| `dir` | string | `"recv"` or `"send"`. |
| `ok` | boolean | `false` if the params could not be read as the expected shape. |
| `params` | table | List of parameters in the same form the [network](network.md) builders produce: `{t = "float", v = 1.5}`, `{t = "vec3f", x = , y = , z = }`, `{t = "array", items = {...}}`. |

### Editing outgoing events

`net_send` callbacks may change the event before it leaves.

```lua
events.net_send:set(function(e)
	e.params[2].v = 0.3
	e.params[3]:set(1)
	-- e.drop = true
end, "SetInput")
```

| Edit | Effect |
|---|---|
| `e.params[i].v = x` | Plain assignment to the value of a parameter. |
| `e.params[i]:set(...)` | The same with a type check. `set(x)` for numbers, strings, `uint`, `int64`, `float`, `double`; `set(x, y, z)` for `vec3f` and `vec3`; `set(x, y, z, w)` for `quat` and `color4`; `set({...9 numbers})` for `mat3`. An `array` has no `set`, edit `items[j]` instead. |
| `e.params[i].x`, `.y`, `.z`, `.w` | Components of vectors, quaternions and colors. |
| `e.drop = true` | The event is not sent. |

Rules:

- Only `params` and `drop` are read back. The number of parameters, their `t` kinds and the number of items in an array stay fixed.
- A value out of range for its kind (an `int` outside 32 bits, a `color4` channel above 255, a NaN or infinite float) is an invalid edit. An invalid edit is logged as an error in the console, all edits of that call are ignored and the original event is sent.
- Edits made after the callback returned are ignored.
- With several scripts the edits chain in load order, and a drop by any script drops the event.
- `net_recv` stays view-only.

Timing: an event that a script subscribed to is held back until the game's next network send (up to about a frame), then sent through the client's own send path, so it can arrive after unsubscribed events that were sent in between. `events.net_send:set(fn)` without a name filter holds every outgoing event, so give the callback a name filter. Events sent by a script through [network](network.md) are shown to `net_send` but cannot be edited.

## Example

```lua
events.chat_message:set(function(m)
	if m.whisper then
		print(m.sender .. " whispers: " .. m.text)
	end
end)

events.net_recv:set(function(e)
	print(e.name, #e.params)
end, "TeleportTo")

events.entity_spawned:set(function(e)
	print("spawned", e.id, e.prefab)
end)
```
