# CS2 entities and game state

Entity tables, cs2.entity, cs2.events, cs2.chat, cs2.inventory, cs2.weapon_profiles, cs2.usermessage, cs2.map, cs2.status, cs2.network and cs2.lineup.

## Entity tables

`native.entity_get(id)`, `native.entity_list(players)`, `entity.get(id)`, `entity.players()`,
`entity.all()`, `cs2.entity.Iterate()`, `cs2.entity.IteratePlayers()` and
`cs2.entity.LookupByHandle(handle)` return entity tables with fields:

`id`, `controller_handle`, `pawn_handle`, `name`, `designer`, `team`, `health`, `max_health`,
`armor`, `ping`, `score`, `mvps`, `money`, `flags`, `speed`, `distance`, `alive`, `dormant`,
`local`, `enemy`, `defuser`, `helmet`, `scoped`, `defusing`, `in_buy_zone`, `in_bomb_zone`, `bot` (no steam id), `controlling_bot`,
`x`, `y`, `z`, `vx`, `vy`, `vz`, `pitch`, `yaw`, `weapon_name`, `clip`, `ammo`, `def_index`, `kind`
(0 player, 1 drop, 2 projectile) and `entity_ptr` for non-player entries. The engine prelude adds
`position` and `velocity` vector objects to tables returned through `entity`.
While the local player is dead, `distance` is measured from the camera, so in chase view it differs from
the ESP, which measures from the watched player.

`entity.player_by_userid(userid)` (needs `cs2.extend()`) resolves a game-event `userid` (the 0-based player slot in event
payloads) to the matching player entity table, or nil when no player matches. `entity.get(id)` instead
takes an entity handle such as `pawn_handle` or `controller_handle`.

Entity methods (shared metatable `cs2.entity`):

| Method | Returns |
| --- | --- |
| `IsValid()` | true when the handle is a player of the snapshot or an entity that still exists |
| `IsAlive()`, `IsDormant()`, `IsEnemy()` | booleans from the player snapshot |
| `GetHealth()`, `GetMaxHealth()`, `GetTeam()` | numbers |
| `GetAbsOrigin()`, `GetAbsVelocity()`, `GetEyePosition()` | `x, y, z` |
| `GetEyeAngles()` | `pitch, yaw, roll` |
| `GetActiveWeapon()` | table with `valid`, `vdata_valid`, `full_auto`, `handle`, `name`, `designer`, `def_index`, `clip`, `secondary_clip`, `zoom_level`, `weapon_group`, `reloading`, `scoped`, `burst_mode`, `burst_shots`, `needs_bolt`, `weapon_mode`, `primary_tick`, `primary_ratio`, `postpone_ready_ticks`, `accuracy_penalty`, `inaccuracy` (from the last command's prediction, else `accuracy_penalty`), `spread_live` (spread of the active weapon mode), `move_inaccuracy`, `air_inaccuracy`, `turning_inaccuracy`, `recoil_index`, `melee`, `damage`, `headshot_multiplier`, `armor_ratio`, `penetration`, `range`, `range_modifier`, `spread`, `throw_velocity`, `max_speed`, `accurate_speed`, `max_speed_mode_0`, `max_speed_mode_1` (`0.34 * max_speed` active mode zero movement inaccuracy speed) or nil |
| `GetPlayerName()` | player name |
| `GetBoundingBox()` | table with `left`, `top`, `right`, `bottom` from the current view matrix, the same box the ESP draws, or nil |
| `GetBoneCount()` | skeleton bone count, or 0 |
| `GetBonePosition(index)` | `x, y, z` world position of bone `index`, or nil |
| `GetBoneName(index)` | bone name string from the model bone name table, or nil |
| `GetHitboxCount()` | number of hitboxes in the skeleton's current model hitbox set, or 0 |
| `GetHitbox(index)` | table with `group`, `shape` (0 box, 1 sphere, 2 capsule), `radius` (world units), `mesh`, `bone`, `id`, world `center_x/y/z`, world AABB `min_x/y/z`/`max_x/y/z` and local bounds `local_min_x/y/z`/`local_max_x/y/z`, or nil |
| `GetModelName()` | model name string, or nil |
| `GetModelPath()` | model path string, or nil |
| `GetMeshGroupMask()` | mesh group mask, or nil |
| `SetMeshGroupMask(mask)` | writes the mesh group mask on the skeleton; returns boolean |
| `GetMaterialGroup()` | material group token, or nil |
| `SetMaterialGroup(token)` | writes the material group token on the skeleton; returns boolean |
| `GetHitboxSet()` | hitbox set index, or nil |
| `SetHitboxSet(index)` | writes the hitbox set index (0 to 255) on the skeleton; returns boolean |
| `GetAttributeCount(dynamic?)` | weapons only, 0 for others: number of econ item attributes in `m_AttributeList` (or `m_NetworkedDynamicAttributes` when true) |
| `GetAttribute(index, dynamic?)` | table `{ id, value, initial, bonus }` for the attribute entry, or nil |
| `GetField(class, name)` | class is `C_CSPlayerPawn` or one of its bases, as the schema declares the field (`m_iTeamNum` is in `C_BaseEntity`). Reads the schema field on the player pawn with the size and type the game's schema gives it (integers, floats, booleans, handles), strings for `m_sz*` and `m_sSanitized*`; other types are guessed from the prefix (`m_b*` boolean, `m_i*`/`m_n*`/`m_h*` 4 byte integer, else float); nil for unknown fields and other classes |
| `SetField(class, name, value)` | writes a boolean or number into a pawn schema field, with the same size and type as `GetField`; returns false for unknown or string fields and other classes |

## `cs2.entity`

- `GetLocalPlayerPawn()` returns the local pawn table or nil, nil also in the main menu.
- `GetLocalPlayerController()` returns a table with `id`, `name`, `team`, `money`, `ping`,
  `score`, `mvps`, `alive` and `local`.
- `GetGameRules()` returns round and C4 state: `valid`, `freeze_period`, `warmup`,
  `match_started`, `bomb_planted`, `round_time`, `time_left` (in freeze time until it ends), `game_phase`, `total_rounds`,
  `overtime`, `win_status`, `win_reason`, `hostages_remaining`, `alive_t`, `alive_ct`,
  `c4_planted`, `c4_ticking`, `c4_defusing`, `c4_site`, `c4_time_left`, `c4_defuse_left`.
- `FirstByDesignerName(part)` searches the snapshot drops and projectiles for a designer name
  containing `part`.

## `cs2.events`

- `Recent()` returns up to the last 32 local event entries with `text`, `level`, `damage`, `hit`
  and `kill`.
- `Stats()` returns `kills`, `deaths`, `damage_dealt`, `damage_taken`, `rounds`, `hits`,
  `round_wins`, `round_losses`, `bomb_plants`, `bomb_defuses`, `bomb_explosions`, `local_plants`,
  `local_defuses` and `headshot_kills`.
- `Shots()` returns the finished records of the shot log, up to the last 64, oldest first: every field
  of `events.aim_ack` below, plus `cmd_tick`, `local`, `inaccuracy`, `spread`, `recoil_index`,
  `eye_x/y/z`, `has_aim`, `aim_x/y/z`, `predicted_all_solid`, `origin_x/y/z`, `predicted_x/y/z`,
  `has_server` and `penetration_count/x/y/z` (the server impacts after the first). A record can still
  change while late answers arrive.

## `cs2.chat`

- `Installed()` reports whether the SayText2 or SayText chat hook is live.
- `Captured()` returns the number of captured chat lines since load.
- `Last()` returns the most recently captured formatted chat line or an empty string.

## `cs2.inventory`

Read-only access to the verified local item catalog (ids verified against `items_game.txt` and
`csgo_english.txt`).

- `Weapons()` returns tables with `def_index`, `key`, `label` and `slot`.
- `PaintKits(slot, filter)` returns up to 128 tables with `id`, `slot` and `label` for the given
  skin slot (0..34 for the 35 skinnable weapons, -1 for the knife finishes) matching `filter`.
- `Knives()`, `Gloves()` and `MusicKits()` return tables with `id` and `label`.
- `Stickers(filter)` and `Keychains(filter)` return up to 128 matching tables with `id` and `label`.
  `Stickers` knows every sticker of the installed game and reads them on its first call.
- `Agents(side, filter)` returns matching agent tables with `id`, `side` (0 CT, 1 T) and `label`.
- `AttributeName(id)` returns the items_game attribute name for a mapped definition id or nil.

## `cs2.weapon_profiles`

Own values per weapon class and per gun. A gun follows its class and a class follows Global for
every value it has not set. `menu.get` and `menu.set` still read and write Global; use this
namespace for a class or a gun. Keys are `"global"`, the classes `pistols`, `smgs`, `rifles`,
`snipers`, `auto_snipers`, `shotguns`, `machine_guns`, and the gun keys (`ak47`, `awp`, `deagle`,
`m4a1_silencer`, ...; `weapon_<key>` is accepted). Knives, the Zeus and grenades have no values of
their own. Only the ids returned by `Settings()` can have own values. Bool settings return and take
Lua booleans, the other kinds use numbers with the same range clamping as the menu.

- `List()` returns `{ key, def_index, label, class, active, overrides }` for Global, then the
  classes, then the guns. Global and the classes have `def_index = 0`. `class` is the class label.
- `Settings()` returns `{ id, kind, group, label }` for every id that can have own values (`kind`
  is `"bool"`, `"int"`, `"float"`, `"combo"` or `"multi"`).
- `Active()` returns the key of the gun in hand, or nil when it is not one of the guns.
- `Get(key, setting_id)` returns `value, source` where `source` is `"override"` (set on this key),
  `"class"` (the gun follows its class) or `"global"`. Unknown keys and ids return nil.
- `GetOverride(key, setting_id)` returns the value set on this class or gun, or nil.
- `Set(key, setting_id, value)` sets an own value on a class or gun and returns true. `"global"`,
  unknown keys or ids and invalid value types return false.
- `Clear(key, setting_id)` removes one own value and returns true for a known class or gun and id.
- `ClearWeapon(key)` removes every own value of one class or gun; `ClearAll()` removes all of them.

A held hotkey wins over own values while it is on; `Get` returns the stored value. See
`examples/weapon_profiles.lua`.

## `cs2.usermessage`

- `Installed()` reports whether the live receive usermessage binding is active.
- `Captured()` returns the number of captured server usermessages since load.
- `Calls()` and `Results()` return how many usermessage envelopes were seen and how many had a known catalog type.
- `Last()` returns the most recently decoded usermessage line or an empty string.

## `cs2.map`

- `Overview()` loads `resource/overviews/<map>.txt` from the game VPK archives for the current map
  and returns a table with `map`, `pos_x`, `pos_y`, `scale`, `rotate`, `material`, `has_bombs`,
  `has_spawns`, `bomb_a_x/y`, `bomb_b_x/y`, `spawn_ct_x/y`, `spawn_t_x/y`, world bounds
  `world_min_x/y`/`world_max_x/y`, and vertical section data `has_lower`, `lower_min_z`, `lower_max_z`
  (when present), or nil when the map name or overview is unavailable.

## `cs2.status`

- `Summary()` returns `version`, `build`, `patterns_resolved`, `patterns_failed`, `patterns_total`,
  `features`, `settings`, `scripts_loaded`, `menu_open`, `secure`, `hidden`, `overlay` and `map`.
- `Format()` returns the same compact multi-line status text used by the status banner.
- `Debug()` returns an array of debug banner lines (version/build, frame rate, pattern counts, user
  command counters and network hook counters).
- `Features()` returns the registered feature names.

## `cs2.network`

- `Stats()` returns `send_installed`, `transmit_installed`, `send_calls`, `transmit_calls`, `delayed`, `fake_latency_ms`, `observed`,
  `sent`, `received`, `sent_bytes`, `received_bytes`, `published`, `routed`, `dropped`, `usermessages`,
  `net_catalog`, `user_catalog`, `last_id`, `last_name` and `installed`.
- `Installed()` reports whether either network hook is live.
- `Recent()` returns up to 32 captured message summaries with `flow` (`send`/`recv`), `name`, `id`,
  `bytes`, `payload_size`, `tick` and `metadata_only`.

## `cs2.lineup`

- `List()` returns lineups with `index` (1-based), `name`, `map`, `kind`, `mode`, `stance`, `x`, `y`, `z`,
  `pitch`, `yaw` and `selected`.
- `Count()` and `Selected()` return the count and the selected 1-based index (0 when none).
- `Select(index)` selects a lineup, `Save(name)` records the local origin, view angles, stance, held
  grenade and detected throw mode as a new lineup (false without a grenade in hand), `Remove(index)` deletes one, and `ApplySelected()` writes
  the selected lineup pitch and yaw to the command angles through the verified `CCSGOInput` path.
