# The Warframe `game` table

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
