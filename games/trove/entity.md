# entity

Entities as the network layer knows them (players, enemies, chests, everything the server spawned). Positions and values come from packets, so they can trail the game's own interpolation by a frame or two. Calls return snapshots: a table you keep does not update.

## entity.local_player

```lua
entity.local_player() -> entity | nil
```

Your own entity, or `nil` before the world is known.

## entity.get

```lua
entity.get(id) -> entity | nil
```

| Parameter | Type | Description |
|---|---|---|
| `id` | number | Entity id. |

## entity.players

```lua
entity.players() -> table
```

List of every player entity, including yourself.

## entity.all

```lua
entity.all() -> table
```

List of every entity.

## Entity fields

| Field | Type | Description |
|---|---|---|
| `id` | number | Entity id. |
| `name` | string | Player name, else the entity name, else the prefab name. |
| `prefab` | string | Prefab name. |
| `entity_class` | number | Entity class id. |
| `x`, `y`, `z` | number | Position. |
| `position` | vector | Same as `x`, `y`, `z`. |
| `vx`, `vy`, `vz` | number | Velocity. |
| `velocity` | vector | Same as `vx`, `vy`, `vz`. |
| `health`, `energy` | number | Current values (0 when unknown). |
| `level`, `mastery` | number | Levels (0 when unknown). |
| `class_id` | number | Player class id. |
| `user_id` | number | Account user id, 0 for non players. |
| `privilege` | number | Privilege level. |
| `scale` | number | Model scale. |
| `is_player` | boolean | A named player. |
| `is_local` | boolean | This is you. |

## Example

```lua
events.tick:set(function()
	local me = entity.local_player()
	if not me then return end
	local nearest, best = nil, 1e9
	for _, e in ipairs(entity.all()) do
		if not e.is_local then
			local d = e.position:dist(me.position)
			if d < best then nearest, best = e, d end
		end
	end
	if nearest and best < 5 then print("near", nearest.name, best) end
end)
```
