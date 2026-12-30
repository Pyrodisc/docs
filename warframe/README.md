# Lua scripting for Warframe

Write your own features in Lua and load them from the **Scripts** page of the menu. Scripts run on LuaJIT (rolling, Lua 5.1 syntax with the `bit` library) inside the game.

The engine owns the script storage, editor, console and the common libraries. Warframe adds the game library (`game` table and the native mappings the prelude wraps), event forwarding and the game command registry. It exposes state snapshots as well as feature operations: aim lock, cast, fire, reload, teleport, pickup collection, revive, mission helpers, credits, XP, item command, chat and whisper sends, raw network send, packet tools and feature statistics.

## Scripts and console

Scripts live in `Documents\Warframe\.pyrodisc\scripts\`. Use the Scripts page to refresh, create, edit, run, unload and autoload `.lua` files. The Lua console runs `help`, `list`, `load`, `unload`, `reload`, `clear`, `echo`, `lua` and any other input as Lua in the selected script. Per-script UI values are saved under `.pyrodisc\scripts\config\`, sandbox file access under `.pyrodisc\scripts\data\`, and autoload state in `scripts.cfg`.

Scripts get `base`, `string`, `table`, `math` and `bit`; bytecode, `io`, `os`, `debug`, `package`, `ffi`, `dofile` and `loadfile` are unavailable.

## Engine libraries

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

### Events

| Event | Warframe source |
|---|---|
| `render`, `tick`, `shutdown` | Engine runtime |
| `world_changed` | Region manager, entity count, player count, mission state, active regions or mission event tick changed since the previous Present frame |
| `entity_spawned`, `entity_despawned` | Entity `id` added to or removed from the 64-entry entity sample; payload has `id`, `prefab`, `x`, `y`, `z` for spawns and `id` for despawns |
| `net_recv`, `net_send` | Decoded game, control and RepMgr envelopes from the network dispatch; payload has `name`, `id`, `kind`, `direction`, `signature_checked`, `signature_ok`, `error`. Filters match `name` |
| `chat_message` | Emitted when the social chat or notice count changes; payload has `text`, `kind` (0 sent, 1 notice, 2 printed) and `tick` |

Events are emitted on the Present thread during the script tick; `net_recv` and `net_send` also fire for decoded traffic seen by the ws2_32 capture pipeline.

## Warframe `game` table

| Function | Returns |
|---|---|
| `game.info()` | `dll_version`, `dll_build`, `engine_version`, `engine_api_version`, `api_version`, `debug_mode`, `menu_open` |
| `game.player()` | `present`, `local`, `ready`, `pointer`, `has_pos`, `x`, `y`, `z`, `avatar_present`, `avatar_pointer`, `vitals_available`, `health`, `max_health`, `shield`, `max_shield`, `energy`, `max_energy`, `level`, `affinity`, `dead`, `stats_class` |
| `game.camera()` | `has_camera`, `pointer`, `has_controller`, `controller`, `available`, `controller_available`, `fov`, `controller_fov`, `time_active`, `world_time`, `exposure_active`, `exposure`, `fog_active`, `fog`, `x`, `y`, `z`, `quat` (4 numbers), `view_proj` (16 numbers) |
| `game.world()` | `region_manager_present`, `region_manager`, `region_count`, `entity_count`, `entities_available`, `player_count`, `entity_sample_count`, `open_replicas`, `replicas`, `type_names`, `rmi_events`, `rmi_named`, `rmi_count`, `rmi_ready` |
| `game.mission()` | `state`, `active_regions`, `region_count`, `last_smsg`, `last_cmsg`, `last_control`, `has_rmi`, `last_rmi`, `last_rmi_object`, `rmi_count`, `has_reject`, `last_reject_reason`, `has_mission_id`, `mission_id`, `game_c2s`, `game_s2c` |
| `game.network()` | `active`, `capture_enabled`, `raw_datagrams`, `processed`, `dropped`, `backlog`, `datagrams_sent`, `datagrams_recv`, `raw_packets`, `lzf_packets`, `oodle_packets`, `chunks`, `signature_ok`, `signature_bad`, `signature_unchecked`, `parse_errors`, `catalog_game`, `catalog_control`, `catalog_rep`, `catalog_rmi`, `catalog_runtime`, `filter_handlers`, `filter_checked`, `filter_dropped`, `filter_rewritten`, `filter_blocked_no_salt`, `filter_blocked_trust` |
| `game.patterns()` | `resolved`, `total`, `inline_detours`, `gate_reason` |
| `game.commands()` | Array of registered game command names |
| `game.command_usage(name)` | Usage string, or `nil` for an unknown command |
| `game.run_command(line)` | Runs a game command and returns `true` when it exists |
| `game.export_catalog()` | Writes `Warframe\pyrodisc\warframe_catalog.json` in the local app data folder when `network_catalog_export` is on |
| `game.features()` | Feature flags, target, counters and last actions: `aim_enabled`, `trigger_enabled`, `fire_enabled`, `ability_enabled`, `has_target`, `target_id`, `target_distance`, `aim_ticks`, `shots_fired`, `teleports`, `has_saved_position`, `pickups`, `pickups_in_radius`, `credits_calls`, `xp_calls`, `revives`, `end_actions`, `chat_sent`, `chat_notices`, `filter_checked`, `filter_dropped`, `filter_rewritten`, `packets_sent`, `synthetic_pending`, `synthetic_blocked`, `last_combat`, `last_movement`, `last_inventory`, `last_mission`, `last_social` |
| `game.status()` | Array of the 11 feature groups (`Combat`, `Character`, `Movement`, `World`, `Visuals`, `Environment`, `Inventory`, `Items`, `Social`, `Network`, `Mission`); each row has `name`, `enabled`, `reason`, `counters` and `last_action`; also returns `tick_stalled`, `tick_passes`, `tick_age_ms` and `tick_in_progress` |
| `game.anchors()` | Pointer values for `power_suit`, `player_inventory`, `inventory_controller`, `arsenal_controller`, `game_rules`, `irc_mgr`, `relay_hub`, `input_mgr`, `net_driver`, `dynamic_sky`, `fog_volume`, `post_process_volume`, `light`, `zone`, `level_setup` |
| `game.cast(slot)` | Casts ability slot 1 to 4, returns boolean |
| `game.fire()`, `game.reload()` | Sends one left click or reload key, returns boolean |
| `game.aimlock(id)` | Locks the aimbot to an entity id, 0 clears |
| `game.teleport(x, y, z)` | Moves the local player to x, y, z and stores the coordinates for position hold, returns boolean |
| `game.save_position()`, `game.recall_position()` | Save or recall the local avatar position |
| `game.interact()`, `game.collect(id)` | Sends the interact key or moves a pickup object, returns boolean |
| `game.key_tap(vk, hold_ms)` | Queues a virtual-key hold (10 to 10000 ms) through the timed synthetic input queue for live movement and key validation, returns boolean |
| `game.revive(mode)` | Calls the InstantReviveRMI handler on the local avatar |
| `game.mission_action(name)` | `end`, `fail`, `respawn`, `abort`, `continue` or `consumable`; returns boolean |
| `game.credits(amount)`, `game.xp(amount)`, `game.item_command()` | Inventory mutation actions; return boolean |
| `game.chat(text, target, channel)`, `game.whisper(target, text)` | Queue the chat open/type/Enter sequence; return boolean; pending events dispatch when the menu is closed |
| `game.send_hex(hex)`, `game.packet_tool(kind)` | Raw datagram to the last outbound destination, or packet tool kind 0 to 3 |

## Game commands

Commands run on the Present thread. They are available from the Diagnostics page Commands card, from Lua as `chat.run("...")` or `game.run_command("...")`, and from any script via `game.commands()` and `game.command_usage(name)`. Output goes to the Lua console under `commands`, the debug log and the Commands card. The registry mirrors the trove command layout under `core\commands\`; aliases can chain up to four levels.

| Command | Usage | Effect |
|---|---|---|
| `help` | `help [command]` | List commands or show one usage |
| `commands` | `commands` | List every registered command |
| `alias` | `alias | alias <name> <command...> | alias remove <name>` | List or manage aliases |
| `status` | `status` | Runtime summary, plus one line per feature group with enabled state, inactive reason, counters and last action |
| `debug` | `debug` | Build mode, versions, open key, config, binds, scripts, patterns, cursor and feature status |
| `patterns` | `patterns [name filter]` | Pattern resolution table and inline detour state |
| `player` | `player` | Local player state, vitals, position and panel flags |
| `camera` | `camera` | Camera and controller state and FOV |
| `world` | `world` | Region manager, entity sample and replication summary |
| `mission` | `mission [end|fail|respawn|abort|continue|consumable|revive]` | Mission read model summary or a mission helper action |
| `entities` | `entities [player|npc|pickup|object|name filter]` | Entity sample rows |
| `network` | `network [export]` | Capture, dispatch, catalog and send filter counters; optional catalog export |
| `catalog` | `catalog [list|export]` | Embedded catalog counts, runtime entries or JSON export |
| `settings` | `settings [filter]` | List settings ids and values |
| `get` | `get <setting>` | Read one bindable setting |
| `set` | `set <setting> <value>` | Write one bindable setting |
| `toggle` | `toggle <setting>` | Flip a switch or advance a choice |
| `binds` | `binds [list|clear]` | List or clear hotkey binds |
| `config` | `config [list|load|save|delete] [name]` | Read or manage engine config files |
| `esp` | `esp [on|off]` | Toggle the ESP overlay setting |
| `fov` | `fov [on|off|<degrees 20-120>]` | Toggle or set the FOV override setting |
| `aimlock` | `aimlock <entity id|clear>` | Lock or clear the aimbot target |
| `cast` | `cast <1-4>` | Activate an ability slot |
| `fire`, `reload` | `fire`, `reload` | Send one left click or reload key |
| `teleport` | `teleport <x> <y> <z> | teleport save | teleport recall` | Local avatar teleport and save/recall |
| `pickup` | `pickup [interact|auto on|off|collect <id>]` | Pickup interaction, auto pickup toggle or pickup object collection |
| `revive` | `revive` | Call the avatar instant revive handler |
| `credits` | `credits [amount]` | Call the GiveCreditsRMI handler |
| `xp` | `xp [amount]` | Call the avatar XPEventRMI handler |
| `item` | `item` | Call the player item command virtual |
| `chat` | `chat <message...>` | Send a chat line into the game chat input |
| `whisper` | `whisper <target> <message...>` | Send a whisper line |
| `send` | `send <hex>` | Raw datagram to the last outbound destination |
| `packettool` | `packettool [kind]` | Run packet tool kind 0 to 3 |
| `filter` | `filter` | Send filter bridge counters and hold rules |
| `anchors` | `anchors` | Resolved game object anchors |

Commands change menu settings, binds, configs and trigger the mapped feature actions, Lua bindings and network send paths. Rewrites still fail closed without a socket salt.

## Examples

Examples are in [examples/](examples/):

| Example | What it shows |
|---|---|
| [hello_status.lua](examples/hello_status.lua) | `game.info()` and `game.player()` |
| [feature_control.lua](examples/feature_control.lua) | F8-triggered ability cast, teleport and feature counters |
| [entity_chat.lua](examples/entity_chat.lua) | Chat capture and drawing entity names in `events.render` |
| [net_log.lua](examples/net_log.lua) | Logging decoded network messages |
