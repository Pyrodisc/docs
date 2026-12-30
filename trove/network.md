# network

Send NetEvents to the world connection. Sends are queued and go out on the next frame. They are dropped if there is no world connection or the own entity id is not known yet.

## network.connected

```lua
network.connected() -> boolean
```

A world connection exists.

## network.self_id

```lua
network.self_id() -> number
```

Own entity id, 0 if unknown.

## network.leaderboard_seq

```lua
network.leaderboard_seq() -> number
```

Number of LeaderboardEntries messages received from the world server so far. Send `GetLeaderboardInternal` and wait for this to change to check the server is still answering.

## network.send_event

```lua
network.send_event(name, session_key, params, entity) -> boolean
```

| Parameter | Type | Description |
|---|---|---|
| `name` | string | NetEvent name as the game sends it. May be empty or contain NUL bytes. |
| `session_key` | number | Session key of the event (the component the event belongs to). |
| `params` | table | List of parameters made with the builders below. At most 64. |
| `entity` | number, optional | Entity id to put in the event instead of the own entity id. |

Returns `true` when the event was queued. The names, keys and parameter types come from the game; check them against a capture or `net_send` events before using an event you have not seen.

```lua
network.send_event("SetEyeColor", 110, { network.color4(255, 0, 0, 255) })
network.send_event("\0", 362, { network.int64(999), network.int(1), network.int(10), network.int64(3) })
```

## network.send_raw

```lua
network.send_raw(data) -> boolean
```

Sends `data` as-is as the plaintext of one world frame (the Pyrodisc menu frames and encrypts it). Use it for raw message bytes, for example a message with a bad length or an unknown type. Returns `true` when the bytes were queued.

```lua
network.send_raw("\5\0\0\0\59\97\169\6\15")
```

## network.slash

```lua
network.slash(command, args) -> boolean
```

Sends a server slash command (the world connection `SlashCommand`), for example `network.slash("mode", "1")`. `command` has no leading slash.

## network.ability_id

```lua
network.ability_id(name) -> number | nil
```

Item id of an ability the own player holds, by its full name (`"abilities/icemage/basic_attack"`). `nil` when it is not found or there is no player.

## network.begin_interaction / network.end_interaction

```lua
network.begin_interaction(target, name) -> boolean
network.end_interaction() -> boolean
```

`BeginOrQueueInteraction` on an item id (what using the ability does) and the matching `EndInteraction`. The interaction sequence is filled in at send time. `name` is empty for abilities.

## network.item_rpc

```lua
network.item_rpc(item, session_key, behavior, method, args) -> boolean
```

Sends `ReceiveItemRPCFromClient` for an item with the interaction sequence as holder, filled in at send time. `args` is a list of builders (at most 16), for example `{ network.vec3f(...), network.vec3f(...) }` for `SetProjectileOrigin`. The session key and behavior id depend on the item; read them from a `net_send` of the game's own call.

## Parameter builders

| Builder | Wire type | Fields |
|---|---|---|
| `network.int(v)` | Int | `v` |
| `network.uint(v)` | UInt | `v` |
| `network.int64(v)` | Int64 | `v` (numbers above 2^53 lose precision, pass a decimal string instead) |
| `network.str(v)` | String | `v` |
| `network.float(v)` | Float | `v` |
| `network.double(v)` | Double | `v` |
| `network.bool(v)` | UInt 0 or 2 | |
| `network.vec3f(x, y, z)` | three floats | |
| `network.vec3(x, y, z)` | three ints | |
| `network.quat(x, y, z, w)` | quaternion | |
| `network.color4(r, g, b, a)` | four bytes | |
| `network.array(items)` | array of parameters | `items` is a list of builders |

The builders return plain tables (`{t = "float", v = 1}`), the same shape [events](events.md) delivers in `net_recv` and `net_send`. In `net_send` the values can be edited, see [Editing outgoing events](events.md#editing-outgoing-events).

## Example

```lua
events.net_send:set(function(e)
	if e.name == "MovementUpdate" then return end
	print("sent", e.name, e.session_key, #e.params)
end)
```
