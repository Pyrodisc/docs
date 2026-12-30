# Engine libraries and events

Every script receives the engine prelude tables: `ui`, `render`, `entity`, `network`, `chat`, `menu`, `files`, `common`, `events`, `vector`, `color` and `keys`. Warframe maps the prelude's `native` functions as follows:

| Prelude | Warframe behavior |
|---|---|
| `render.screen_size`, `render.world_to_screen`, `render.text_size`, `render.text`, `line`, `rect`, `rect_filled`, `circle`, `circle_filled`, `triangle_filled` | Screen and drawing through ImGui; `world_to_screen` uses the snapshot camera view-projection and fails when the camera is unavailable; drawing only works inside `events.render` |
| `entity.get(id)`, `entity.all()`, `entity.players()` | Entity sample from the RegionMgr metadata map (`game_state::g_state.entities`, up to 64 entries). Fields: `id`, `name`, `prefab`, `entity_name`, `entity_class`, `class_id`, `kind`, `x`, `y`, `z`, `position`, `velocity`, `health`, `max_health`, `has_health`, `energy`, `level`, `mastery_level`, `user_id`, `privilege_level`, `scale`, `is_player`, `is_local` |
| `entity.local_player()` | Returns the entity snapshot entry with id equal to the local avatar id |
| `network.connected()` | True while the network module hooks are installed |
| `network.self_id()` | Local avatar id |
| `network.send_event(name, key, params)` | Sends `type_table`, `ping`, `replay` or `chat` (with `key` as the text), or sends a raw hex datagram when `name` is hex bytes |
| `network.ability_id(name)` | Returns the ability slot index for a single digit 1 to 4 string, else 0 |
| `network.begin_interaction(target, name)` | Calls `items::interact_once` and returns the result |
| `network.end_interaction()` | Returns true |
| `network.item_rpc(item, key, behavior, method, args)` | `method = "credits"` calls `give_credits(item or key)`, `"xp"` calls `give_xp(item or key)`, anything else calls the player item command virtual |
| `network.slash(command, args)` | Sends `/<command> <args>` through the chat input send path |
| `chat.print(text, color)` | Logs the text to the script log and records a printed notice in the social chat ring |
| `chat.send(text, channel)` | Queues the chat open/type/Enter sequence for the named channel; runs while the menu is closed and waits on close when the menu is open |
| `chat.whisper(to, text)` | Queues `/w <to> <text>` through the same synthetic chat sequence |
| `chat.run(command_line)` | Runs a game command through the registry and returns its result |
| `menu.ids()`, `menu.get(id)`, `menu.set(id, value)` | Lists and reads or writes bindable menu settings by id, including every feature setting |
| `common.notify(text, kind)`, `common.cursor()`, `common.menu_open()`, `common.time()`, `frame()`, `key_down(vk)`, `key_pressed(vk)` | Engine overlay toast, cursor, menu state, time, frame and key state |
| `files.*` | Sandboxed reads and writes under `.pyrodisc\scripts\data\` |
| `ui.*` | Script UI groups, switches, sliders, combos, inputs, color pickers, buttons and labels |

## Events

| Event | Warframe source |
|---|---|
| `render`, `tick`, `shutdown` | Engine runtime |
| `world_changed` | Region manager, entity count, player count, mission state, active regions or mission event tick changed since the previous Present frame |
| `entity_spawned`, `entity_despawned` | Entity `id` added to or removed from the 64-entry entity sample; payload has `id`, `prefab`, `x`, `y`, `z` for spawns and `id` for despawns |
| `net_recv`, `net_send` | Decoded game, control and RepMgr envelopes from the network dispatch; payload has `name`, `id`, `kind`, `direction`, `signature_checked`, `signature_ok`, `error`. Filters match `name` |
| `chat_message` | Emitted when the social chat or notice count changes; payload has `text`, `kind` (0 sent, 1 notice, 2 printed) and `tick` |

Events are emitted on the Present thread during the script tick; `net_recv` and `net_send` also fire for decoded traffic seen by the ws2_32 capture pipeline.
