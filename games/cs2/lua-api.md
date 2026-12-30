# CS2 Lua bindings

CS2 adds bindings to the engine Lua runtime. The engine provides the sandbox, `events`, `render`,
`ui`, `menu`, `files`, `vector`, `color` and `keys` libraries. The `menu` library is id-based
(`menu.ids()`, `menu.get(id)`, `menu.set(id, value)`, `menu.open()`), so it exposes every registered
setting automatically, including the `combat_legit_*` set and the combat drawing settings
(`combat_aim_draw_fov`, `combat_aim_draw_target`, `combat_pen_preview`, `combat_bt_ghosts`). CS2 also
defines the `globals`, `engine`, `input`, `schema`, `trace`, `netchan`, `console`, `panorama` and `cs2`
globals and adds the native functions that make the engine's `entity` and `network.connected` helpers
work with the CS2 snapshot.

All values come from the live game snapshot and the schema table. Entity reads are snapshot-backed;
`SetField` writes boolean and numeric pawn schema fields. The `console` namespace and the `cs2.chat`
query use the game client's command and chat paths.

## Engine libraries and events

The engine sandbox provides `render`, `ui`, `common`, `files` and `colors`/`vector` helpers.
Event callbacks are registered on the event tables, not by calling the table: use
`events.render:set(function() ... end)` and `events.tick:set(function() ... end)` (and the same for
`shutdown`, `world_changed`, `entity_spawned`, `entity_despawned`, `chat_message`, `net_recv` and
`net_send`); remove a callback with `events.render:unset(fn)`. The `events.render` callback draws every
frame with the `render` functions (`screen_size()`, `world_to_screen()`, `text_size()`, `text()`,
`line()`, `rect()`, `rect_filled()`, `circle()`, `circle_filled()`, `triangle_filled()`).
`render.screen_size()` and `render.text_size()` return one vector (`screen.x`, `screen.y`), not two
return values. `files.write/read/exists/remove/list` operate on `Documents\CS2\.pyrodisc\scripts\data`.

### `cs2.extend()`

Call `cs2.extend()` once at the top of a script that uses the CS2 additions to the engine tables. The
engine creates `render`, `events` and `entity` after the CS2 bindings load, so the additions are only
there after this call: the draw helpers under "Rendering resources and draw helpers", the gameplay and
game events, own events (`events.custom`, `events.fire`), `events.On`, `events.Off` and `entity.player_by_userid`. The globals `projection`, `esp`,
`indicators`, `sounds`, `particles`, `log` and `cs2` work without it.

## `json`, `database`, `clipboard`

`json.encode(value)` and `json.decode(text)` return nil and a message for what they cannot do: bad
text, invalid UTF-8, NaN or infinity, a table that contains itself, more than 64 levels.

- A table with the keys 1 to n is an array, one with string keys an object, anything else an error.
  An empty table is `{}`; `json.array()` or `json.array(t)` marks one as `[]`, and decoded arrays
  carry the mark.
- `json.null` stands for `null`, both ways. An array with a `nil` in it has to hold `json.null` there.
- Object keys are written sorted. A number with more than 15 digits loses precision like any Lua
  number (a SteamID64 belongs in a string).

`database` is a store of each script's own that lasts over restarts, holding what JSON can hold:
`database.set(key, value)` returns true or nil and a message (`nil` deletes), `database.get(key,
default?)` returns a copy, `database.delete(key)` whether the key was there, `database.keys()` the
keys sorted. It is one file, `scripts\data\database\<script file>.json`, of at most 256 KiB,
written on every `set`, so do not call it every frame. Renaming the script does not move it. Other
scripts can reach the file through `files`, so it is no place for secrets.

`clipboard.get()` returns the text of the Windows clipboard, or nil and a message;
`clipboard.set(text)` returns true, or nil and a message. Text only, UTF-8, up to 64 KiB.

## Own events

After `cs2.extend()`, `events.fire(name, data)` sends one value (anything `json.encode` takes) to every
script that listens with `events.custom(name):set(function(data) ... end)`, the sender included;
`:unset(fn)` removes it. A name is 1 to 64 letters, digits, `_`, `.` or `-`. Own events are apart from
game and engine events: firing `player_death` reaches `events.custom("player_death")` only. They arrive
on the next frame, each handler gets its own copy, and an error in one handler leaves the others
running (the script with the error is unloaded, as for every event). `fire` returns true, or nil and a
message: over 64 KiB, or 256 events already waiting.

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

## `console`

- `Available()` reports whether the verified `Source2EngineToClient001` client command path resolved.
- `Execute(command)` submits a client command string through that path and returns a boolean.
- `Say(text, team)` builds `say "text"` or `say_team "text"` with quotes and control characters
  stripped, submits it and returns a boolean.
- `GetVar(name)` reads a numeric client convar into a number through the verified `ICvar`
  find-handle and handle-resolve slots; nil when missing, blocked or not numeric.
- `GetVarInfo(name)` returns a table with `value`, `flags` and `type` for any numeric convar that
  `get_float` accepts, or nil.
- `SetVar(name, value)` writes a float convar value and returns a boolean; only type 7 (float)
  convars without the blocked flag are written. The value from before is given back when the script
  that wrote it last unloads.
- `ListVars(filter)` walks the ICvar handle table (slots 12 and 13), resolves each handle and returns
  up to 128 numeric convars whose name contains `filter`, as tables with `name`, `value`, `type` and
  `flags`; blocked entries, developer-only convars (flag 2) and non-numeric types are skipped.

## `panorama`

The global `panorama` table (also exposed as `cs2.panorama`) queues JavaScript and panel operations to the game main thread. Operations are asynchronous: calls return whether the work was queued, and the script or panel change runs on a later main-loop frame. A missing target panel or a JavaScript exception is handled on the main thread and does not throw into Lua. Up to 64 scripts of 64 KiB each can be pending.

- `panorama.available()` reports whether the Panorama UI engine slot and the main-thread bridge are ready.
- `panorama.execute(script, target?)` queues a JavaScript string. With `target` omitted or empty it runs in the global V8 context; with a panel id or `panorama.find` handle it runs in that panel's context so `$.GetContextPanel()` and `$("#child")` work. Panel scripts resolve the target by matching the context panel id first, then `$("#id")`, then the context panel. `panorama.run_script` is an alias.
- `panorama.loadstring(script, target?)` returns a callable that queues the script when called, or `nil, reason` for an empty script or invalid target. Example: `panorama.loadstring([[GameStateAPI.SubmitPlayerReport(...)]], "CSGOMainMenu")()`.
- `panorama.find(id)` returns a panel handle with `:id()`, `:set_visible(on)`, `:set_text(text)`, `:set_style(props_or_name, value?)`, `:add_class(name)`, `:remove_class(name)`, `:set_class(name, on)`, `:execute(script)`, `:dispatch_event(name, ...)` and `:create(kind, id, props?)`. The handle stores the panel id and resolves the live panel on every queued operation, so it follows panel recreation.
- Top-level `set_visible(target, on)`, `set_text(target, text)`, `set_style(target, props_or_name, value?)`, `add_class`, `remove_class` and `set_class` accept a panel id or handle and queue the same operations. Visibility uses the native panel visibility setter with the original visibility saved on first use.
- `set_style` accepts a table such as `{ opacity = 0.5, backgroundColor = "rgba(0,0,0,0.8)" }` or a property name and value. Values are assigned through `panel.style[...]`.
- `panorama.native_visible(id_or_handle, on)` sets native panel visibility directly with original-state save, `panorama.restore(id_or_handle)` restores the visibility, clears every style property touched on that panel (opacity returns to 1, other properties to the stylesheet default), restores class flags, clears changed text, deletes panels created under it and drops the saved state. Tracking resets on map change. A script that unloads gets the same restore for what it changed (not for `execute` or `dispatch_event`). What a JavaScript string or an event changed stays, the mod cannot tell what it was: undo it yourself in `events.shutdown`. That works when the script is unloaded, not when the whole menu is unloaded (END), where the queue no longer runs.
- `panorama.notify(text, seconds?, rgb?)` creates a script Label toast under the native `Hud` panel at the top center; it removes itself after the timeout. `panorama.popup(title, body, seconds?, rgb?)` creates a centered script popup card with the same lifetime. Both use the verified `$.CreatePanel` and `$.Schedule` paths and are removed with panel recreation on map change.
- `panorama.dump(tag)` queues a main-thread panel map dump of the live Panorama panels and visibility flags into the game log for diagnostics.
- `panorama.dispatch_event(name, ...)` queues `$.DispatchEvent(name, ...)` in the global context; a panel handle's `:dispatch_event` queues it in that panel's context.
- `panorama.create(kind, parent, id, props?)` queues `$.CreatePanel(kind, parentPanel, id, props)` in the parent panel's context. Property values may be strings, numbers, booleans or nested tables; Lua function callbacks are not bridged yet. Children created through the API are deleted by `panorama.restore(parent)`.

Custom local texture files are not verified; shipped textures remain available through `url("file://{images}/...")` in `backgroundImage`.

Example:

```lua
if panorama.available() then
	local hud = panorama.find("CSGOHud")
	hud:set_visible(false)
	panorama.set_style("CSGOHudReticle", { opacity = 0.5 })
	panorama.execute("GameInterfaceAPI.ConsoleCommand('jointeam 0 1')", "CSGOMainMenu")
end
```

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

## `game` colour helpers

- `game.menu_color(setting_id, rgb)` sets the colour of a colour-paired setting (for example
  `game.menu_color("vis_chams_enemies", 9408511)`); `game.menu_color_get(setting_id)` returns the
  stored RGB integer or nil when the setting has no colour.
- `game.menu_get(setting_id)`, `game.menu_set(setting_id, value)` and `game.menu_ids()` read and write
  the engine settings table from Lua.
- A chams `*_material` setting is 0 to 7: Flat, Lit, Metal, Glass, Ghost, Glow edge, Textured, Pulse. The numbers of
  removed looks are still taken: 8 and 9 (Flicker, Strobe) become 7, 10 to 16 become 0. `menu_get` gives the new
  number from the next frame on.

## `cs2.screenshot`

- `Capture()` requests a back buffer capture of the next presented frame; the BMP is written under
  `.pyrodisc\saved\screenshots`.
- `Status()` returns `pending`, `ok`, `count`, `width`, `height`, `path` and `message` for the last
  capture request.

## `cs2.banner`

- `Show(kind, text)` queues a top-centre banner for `hud_banner_duration` ms. `kind` is `info`,
  `success`, `warning`/`warn`, `error` or `debug`; unknown kinds fall back to `info`.
- `Count()` returns the number of banners currently in the queue (expired entries are removed on the
  next UI frame).

## `cs2.commands`

- `Execute(line)` runs a game command and returns `ok, output`. `ok` is false for an unknown command.
- `Help()` returns the command help text.
- `Known(name)` reports whether the name is a game command.

Commands: `help`, `status`, `patterns`, `entities [filter]`, `players`, `config
list|active|save <n>|load <n>|delete <n>|export <n>`, `keybinds
list`, `hud list|on <w>|off <w>|reset [w]|opacity <w> <value>`, `lineup
list|save <name>|select <n>|go|remove <n>`, `netinfo`, `hitrate` (hit rate per gun on this map, also printed to the game console), `banner <text>`, `menu` and `lua <code>`.

## `cs2.config`

Thin wrappers over the engine config store (`Documents\CS2\.pyrodisc\configs`); the Config page uses
the same functions.

- `List()` returns config names, `Active()` and `Last()` the active and last loaded names.
- `Save(name)`, `Load(name)`, `Delete(name)` and `Refresh()` return/succeed like the Config page
  actions (`Delete` moves the config to Recently deleted).
- `Export(name)` returns the config text or nil; `Import(text)` creates a config from text and returns
  its name or nil.

## `cs2.hud`

- `Windows()` returns the HUD window tables (`watermark`, `hotkeys`, `players`, `bomb`, `grenades`,
  `events`, `drops`, `spectators`, `economy`, `status`, `debug`).
- `Get(name)` returns one window table with `id`, `open`, `opacity`, `title`, `max_rows`, `x`
  and `y`, or nil.
- `SetOpen(name, on)` shows or hides a window.
- `Set(name, key, value)` updates `opacity` (10..100), `max_rows` (1..30, the rows the window is high unless Dynamic rows is on), `title` or `open`; returns false for an unknown window or key.
- `Reset(name?)` resets one window or all windows and their settings.

Every HUD window is draggable while the menu is open. The state serializes to the config as
`hud.<name>.*` keys.

## `cs2.keybinds`

- `List()` returns bound settings with `id`, `label`, `key`, `key_code`, `mode` (`toggle`, `hold`,
  `set`) and `value`.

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

## `globals`

Fields are resolved live through the table metatable: `curtime`, `frametime`, `realtime`,
`tickcount`, `framecount`, `maxplayers`, `tickinterval` (1/64 placeholder until the server tick
interval is decoded) and `map_name` (short map name, empty when unavailable).

## `engine`

- `GetBuildNumber()` returns the engine2 build number or nil.
- `GetScreenSize()` returns width, height.
- `GetViewAngles()` returns pitch, yaw, roll or nil.
- `GetClientTick()` returns the client tick or nil.
- `GetServerTick()` returns the server tick count.
- `GetLevelName()` returns the map name or an empty string.
- `GetDisplayMode()` returns nil until a display mode source is mapped.

## `input`

- `GetViewAngles()` returns pitch, yaw, roll.
- `SetViewAngles(pitch, yaw, roll?)` sets the view angles and returns a
  boolean; user command angle writes follow the view angles.
- `KeyDown(vk)` and `MouseDown(button)` (0 left, 1 right, 2 middle) report the local user input
  state through `GetAsyncKeyState`. `MouseDown` is false while our menu is open. With a game cursor, or
  for a button held over a cursor, it is true only if the game attacks with that button (left and right).
- `HeldKeys()` and `HeldMouse()` return the counts of keys and mouse buttons currently held by the
  tracked feature input layer.

## `schema`

- `GetOffset(class, name)` and `GetField(class, name)` return the verified offset or nil.
- `Count()` returns the schema field count.
- `Field(index)` returns a table with `class`, `name` and `offset` (1-based index).

## `trace`

- `Available()` reports whether trace queries are available.
- `Ray(x1, y1, z1, x2, y2, z2)` traces a line ignoring the local pawn and returns a table with
  `ran`, `hit`, `all_solid`, `fraction`, `entity` (snapshot handle or 0) and the surface normal
  `normal_x`, `normal_y`, `normal_z`.
- `Visible(target_id)` traces from the local eye to the target head and returns a boolean. When the
  trace path is unavailable it returns false.
- `Ray(start, end, filter?)` accepts point tables or six coordinates and an optional `trace.Filter`.
  Results add `end_x`, `end_y`, `end_z`, `x`, `y`, `z` and `start_x/y/z` alongside `ran`, `hit`,
  `all_solid`, `fraction`, `entity` and `normal_x/y/z`.
- `Hull(start, end, mins, maxs, filter?)` sweeps a box from start to end and returns what `Ray` with points returns;
  `x`, `y`, `z` is where the box stops. `mins` and `maxs` are the box's corners relative to that point. It ignores
  the local player and nobody else: a filter's contents mask and flags count, its ignored entities do not.
- `Filter()` returns a `TraceFilter` with `SetIgnoreEntity(entity_or_id)`, `AddIgnoreEntity(...)`,
  `ClearIgnore()`, `SetContentsMask(mask)`, `SetFlags(flags)` and `SetObjectSetMask(mask)` (the
  object set mask is passed as the trace contents mask; multiple ignores are applied by advancing
  past ignored hits).
- `Bullet(start, end, filter_or_opts?)` follows one bullet (one pellet of a shotgun) from start to end the
  way the Ragebot does, with the game's own wall functions. Optional `opts`: `damage` (defaults to the local
  active weapon), `penetration`, `range_modifier`, `headshot_multiplier`, `armor_ratio`, `min_damage`,
  `max_penetrations` and `filter`. Returns `{ ran, count, damage, impacts }`; each impact has `entity`,
  `is_player`, `x/y/z`, `normal_x/y/z`, `fraction`, `distance`, `thickness`, `hitgroup`, `damage` and
  `victim_health`.
  - It stops at the first player whose hitboxes the line meets. `damage` is then that player's health damage with body
    part, armor and helmet, else what the bullet still has at the end point. The loss over distance is in both.
  - `damage` is 0 when the bullet does not get there, goes through more walls than `max_penetrations` (the
    game itself stops after 4) or has less than `min_damage`.
  - A wall's impact has the damage that leaves it, 0 where the bullet ends in it. Too much wall in total can
    stop a bullet without an impact.
  - Of the `filter` only ignored players count: they are not the one it stops at. Contents mask and flags do
    not change a bullet.
  - `ran` is false when nothing could be traced, for example without a local player.
- `IntersectSphere(start, end, center, radius)` and `IntersectCapsule(start, end, a, b, radius)`
  return `{ hit, fraction, x, y, z, normal_x, normal_y, normal_z }` for the segment start to end.
- `projection.ellipse(center, radii, yaw_deg?)` returns `{ left, top, right, bottom, x, y, rx, ry,
  valid }` projected with the current view matrix.

## `netchan`

- `stats()` returns `send_hook`, `transmit_hook`, `send_calls`, `transmit_calls`, `delayed`, `fake_latency_ms`, `observed`,
  `sent`, `received`, `sent_bytes` and `received_bytes`.
- `decode_net(id, payload)` and `decode_user_message(type, payload)` decode protobuf payloads
  with the catalog schemas and return a text description.
- `message_name(id)` and `user_message_name(type)` resolve catalog names.
- `net_count()` and `user_count()` return catalog counts.
- Native receive capture and send splice are active; Lua `on_message` and send/filter bindings are not exposed.

## Rendering resources and draw helpers

`render` keeps the original primitives and adds loaded resources, fonts, shaders, blur and 2D
transforms. Resources are owned by the script that created them (per-script and global limits below),
load asynchronously and are cleaned up on script unload, reload, map change, device reset and shutdown.
Everything in this section needs `cs2.extend()`.

- `render.LoadImage(path, opts?)` decodes PNG, JPEG, BMP or GIF from `scripts/data` with WIC.
- `render.LoadImageRGBA(width, height, pixels, opts?)` uploads a raw RGBA byte string or table.
- `render.LoadSVG(source_or_path, width?, height?, opts?)` rasterizes SVG with nanosvg.
- `render.LoadGIF(path, opts?)` decodes all frames (up to 256) with per-frame delays. GIF frames are composed
  (offset, disposal, transparency), so optimized GIFs play. An icon file with several sizes fails with an
  error, in `LoadImage` too.
- `render.LoadGameTexture(path, opts?)` decodes a VPK VTEX texture under `panorama/` or `materials/`.
- `render.LoadAvatar(player, opts?)` returns a failed handle; no verified local avatar source exists.
- Options: `max_size` (default 4096, clamped 1..4096). Images decode on the next tick; `opts.async`
  is accepted, all loaders are asynchronous.
- Handles: `loaded()`, `failed()`, `error()`, `size()`, `width()`, `height()`, `frames()`, `release()`.
  `render.DrawImage(img, min, max, color?, opts?)` takes `uv0`, `uv1`, `rounding`, `rotation`, `pivot`
  and `frame` (0 is the first); without `frame` animated GIFs advance automatically. `render.image_quad(image, p1, p2, p3, p4, color?, uv0?, uv1?)`
  draws a quad, `render.world_plane(image, origin, right, down, color?, opts?)` projects four world
  corners and `render.world_text(size, world_pos, color, flags, text, opts?)` draws billboard text.
- `render.LoadFont(source, opts?)` accepts `bundled:quicksand`, `system:<family>` (restricted to
  the Windows Fonts folder), or `file:<path>` in `scripts/data`. Options: `size`, `outline` (0..4), `shadow`,
  `shadow_offset`, `oversample_h`/`oversample_v` (1..4), `hinting` (`auto` maps to pixel snap, `none`
  disables it), `pixel_snap`, `msdf` (returns nil; no MSDF atlas generation). Methods: `valid()`,
  `name()`, `release()`.
- `render.text_ex(size, pos, color, flags, text, opts?)` supports `font`, `outline`, `outline_color`,
  `shadow`, `shadow_offset`, `shadow_color`, `wrap`, `rotation`, `pivot`; alignment flags `l/c/r`,
  `t/v/b` and legacy `o` apply. `render.text_measure(font, size, text, opts?)` returns
  `{ width, height, lines }`.
- Shapes: `render.rect_gradient(min, max, tl, tr, br, bl, rounding?)`,
  `render.line_gradient(a, b, ca, cb, thickness?)`, `render.rect_shadow(min, max, color, rounding?, spread?)`,
  `render.glow(center, radius, color, intensity?)`, `render.glow_rect(min, max, color, rounding?, blur?)`,
  `render.capsule(a, b, radius, color, thickness?, filled?)`, `render.capsule_filled(...)`,
  `render.arc(center, radius, start_deg, end_deg, color, thickness?)`. Gradient rectangles use axis
  aligned corners.
- Transforms and clip: `render.push_clip(min, max)`, `render.pop_clip()`,
  `render.push_transform({ translate = vector, rotate = degrees, scale = number_or_vector, pivot = vector })`,
  `render.pop_transform()`. Depth limits are 16 clips and 8 transforms; unclosed clips are unwound
  when another script draws and unclosed transforms at the next frame. New draw helpers, text and images honor the transform stack.
- `render.backdrop(min, max, { blur = 0..16, rounding = 0, tint = color, opacity = 1 })` and
  `render.blur(min, max, radius, opts?)` blur the game frame behind the overlay with a single-pass
  screen-space shader. Limit: 8 per script and 32 per frame; one backbuffer copy per frame when used.
- `render.CreateShader(source, callback?)` compiles an HLSL `ps_4_0` pixel shader with `main`. Contract:
  `cbuffer UserParams : register(b0) { float4 params[8]; }`,
  `cbuffer ShaderGlobals : register(b1) { float4 rect; float4 screen; float4 timing; }`,
  `Texture2D texture0 : register(t0)`, `Texture2D backdrop : register(t1)` and
  `SamplerState sampler0 : register(s0)` with input `pos`, `col`, `uv`. `callback(shader, ok, error)`
  runs on the render tick after compile. Methods: `loaded()`, `failed()`, `error()`, `release()`.
  `render.DrawShader(shader, min, max, opts?)` takes `params` (up to 32 floats), `image`, `backdrop`,
  `uv0`, `uv1`, `color`, `blend` (`alpha`, `additive`, `premultiplied`) and `rounding` (reserved).
  Limits: 16 shaders per script, 64 global, 32 KB source; 16 shader draws per script per frame, 512
  total per frame. D3D11 only (CS2 is fixed to D3D11).
- Limits: 64 images per script and 256 global; 4096 px max dimension; 32 MB decoded per image,
  64 MB per script and 256 MB global. Fonts: 8 per script and 32 global. Violations return clear Lua
  errors and leave existing resources intact.

## Projection helpers

`projection` exposes view-space helpers in logical screen pixels matching `render.world_to_screen`:

- `projection.view_matrix()` returns the 16 row-vector view matrix values or nil.
- `projection.world_to_screen(vec)` returns a vector or nil.
- `projection.bounds(min, max)` returns `{ left, top, right, bottom, valid }` for a world AABB.
- `projection.rect(center, half_extents, yaw_deg?)` returns the screen bounds of a yaw-rotated box.
- `projection.sphere(center, radius)` returns `{ x, y, rx, ry, valid }`.
- `projection.capsule(a, b, radius)` returns `{ x1, y1, x2, y2, radius, valid }`.
- `projection.hitbox(entity_or_id, index)` returns `{ shape, bounds, ellipse, capsule, valid }` using the
  player snapshot hitboxes (`shape` 0 box, 1 sphere, 2 capsule).

## Script ESP layers and indicator stack

- `esp.AddText(label, callback, opts?)`, `esp.AddBar(label, callback, opts?)` and
  `esp.AddItem(label, callback, opts?)` register dynamic layers in the ESP layout system. They
  appear as palette layers in the ESP editor, in the enemy/team/self layouts and in the preview.
  Options: `id` (stable element id), `targets` (`"enemies"`, `"team"`, `"self"`, `"all"` or mask),
  `enabled` (default true). New enabled layers are auto-placed into their target layouts and follow
  the layout slot, style, scale, alpha and menu-open behavior. Handles support `set_callback(fn)`,
  `set_visible(bool)` and `remove()`.
- Callbacks receive `(entity, ctx)` where `entity` matches the `cs2.entity` table shape (the preview
  supplies a sample entity) and `ctx` has `left/top/right/bottom/width/height/x/y`, `visibility`,
  `alpha`, `scale`, `target` and `preview`. `visibility` is true for teammates, which are not traced.
  - Text callback returns `text[, color]` or `{ text = ..., color = ... }`.
  - Bar callback returns `fraction[, text[, color]]` or `{ fraction = ..., text = ..., color = ... }`.
  - Item callback returns `image_or_text[, color]` or `{ image = image, text = ..., color = ..., size = ... }`.
- `indicators.Text(label, text, color?)`, `indicators.Lines(label, lines, color?)`,
  `indicators.Spinner(label, color?)` and `indicators.Icon(label, image, color?)` add script entries to
  the same stack as the Active features list (position and color come from
  Panorama > HUD). Handles expose `visible`, `text`, `label`, `order`,
  `color` properties and `set_visible`, `set_text`, `set_label`, `set_color`, `set_order`, `set_image`,
  `set_spinner_speed`, `remove`. Capacity is 64 items; entries are removed on script unload.

## Menu and UI scripting

The engine's own API: `ui.create(title, icon?)` creates a group on the Scripts page with the controls
`switch`, `slider`, `combo`, `input`, `color_picker`, `button` and `label`. Elements have `get()`,
`set()`, `set_callback(fn)`, `tooltip`, `label`, `visible` and `disabled`.

`ui.tab(name, icon?)` gives the script an entry of its own in the sidebar, under "Script tabs", that shows the same
groups. Call it while the script loads. The name is shown as written and cut to the sidebar's width, `""` takes the
entry away, and an unknown icon name gives the script icon. The entry goes when the script unloads or fails; a tab
that was open comes back with a reload.

## Logging, sounds and particles

- `print(...)` and `common.log(...)` write to the engine log.
- `log.Event(text, opts?)` adds a plain line to the Events HUD window. Options: `level` (`"info"`,
  `"success"`, `"warn"`, `"error"`, `"debug"`), `dedupe = true`, `dedupe_ms = 250`. Repeated lines
  within the dedupe window coalesce as `xN`.
- `sounds.PlayFile(path, volume?, { loop = false })` plays a WAV file from `scripts/data` (8 MB cap,
  any format Windows can decode) beside whatever else is playing. It returns false for volume 0 and for a
  file that is missing or too big. The file is read in the background, so one Windows cannot decode still
  returns true, stays silent and is named once in the log. A script's loop plays until the script plays
  its next file, the map changes or the script unloads; hit sounds, grenade warnings and other scripts
  leave it running. Eight sounds play at once, then the oldest gives way. `sounds.PlayEvent(name, opts?)` currently
  returns 0 and `sounds.StopEvent(guid)` returns false: the verified Panorama sound event call path
  crashes CS2 when invoked, so event playback stays disabled until a safe call path is verified.
- `particles.Available()` is false, `particles.Presets()` is empty and `particles.Create(name)` returns
  `nil, "particle system unavailable"` until a verified particle manager path and VPCF allowlist exist.

## Events and lifecycle

Existing events keep `events.<name>:set(fn, filter?)` and `:unset(fn)`.

- `events.On(name, fn)` and `events.Off(name, fn)` (need `cs2.extend()`) are the same as `:set` and
  `:unset` for a name held in a string. `On` raises an error for an unknown name.
- `events.world_changed:set(fn)` receives `{ map, previous_map, revision }` when you enter a world, also
  the same map joined again.
- `events.shutdown:set(fn)` runs before resources are released on unload or exit. All script callbacks
  use guarded errors; a failing callback is removed and only that script is marked crashed.

## Gameplay hooks and events

Gameplay callbacks need `cs2.extend()`, are registered with `events.<name>:set(fn)` and removed on unload or with `:unset(fn)`.
All gameplay callbacks run on the Present thread from the captured user command stream (deduplicated by
command number). Script handlers are isolated: a failing callback is removed and marks only its script
crashed; other listeners and the built-in feature loops keep running. Callback-scoped handles are valid
only during the callback that received them; calling their methods later raises a Lua error.

Ordering against built-in features for one command: `input_poll`, `mouse_input`, `create_move` and
`pre_movement` stage early writes that are applied before the built-in combat and movement hooks see the
next command; built-in Ragebot, Legit, anti-aim, silent aim, recoil and movement overrides then run on top
(their overrides win on conflict, button bits are ORed). `post_movement` runs after the built-in present
stage and stages late writes that win over the built-in command angles, move axes and buttons. Script
history overrides are applied to the matching history entry index; early overrides run before built-in
history writes. Those come at the end of the command: they replace a late override in the entry a shot
is fired from and, with Remove recoil or the recoil helper on, in every entry. Script layers are cleared when
no script listens to gameplay hooks or when a script unloads. A command build sees the layers as the last
finished frame left them, never a half written one.

- `events.input_poll:set(fn)` receives an `InputPollContext` with buttons, camera view angles, analog
  axes and mouse delta from the current command. Methods: `GetButtons()`, `SetButtons(mask)`,
  `PressButton(mask)`, `ReleaseButton(mask)`, `IsButtonDown(mask)`, `GetViewAngles()` (pitch, yaw, roll),
  `SetViewAngles(pitch, yaw, roll?)` (writes the camera slot and stages command angles),
  `GetAnalog()` / `SetAnalog(forward, side, up)` (camera-frame axes, -1..1), `GetMouseDelta()` /
  `SetMouseDelta(dx, dy)`, `GetCommand()` (UserCmd handle or nil), `GetTick()`, `GetCurtime()`,
  `GetCommandNumber()`, `GetName()`. `ctx.cmd` resolves to the UserCmd handle.
- `events.mouse_input:set(fn)` receives the same context shape for per-command mouse delta scaling or
  filtering. `events.display_mode_changed:set(fn)` receives `{ width, height, client_width,
  client_height, previous_width, previous_height }` when the backbuffer or client rect changes.
- `events.create_move`, `events.pre_movement` and `events.post_movement` receive a movement context with
  `GetCommand()` / `ctx.cmd` and the context methods above. Button bit values match `sdk::CommandButton`
  (`1` attack, `2` jump, `4` duck, `8` forward, `16` back, `32` use, `64` cancel, `128` left, `256`
  right, `512` moveleft, `1024` moveright, `2048` attack2, `4096` run, `8192` reload, `16384`
  left alt, `32768` right alt, `65536` score, `131072` speed, `262144` walk, `524288` zoom,
  `1048576` weapon1, `2097152` weapon2, `4194304` bullrush, `8388608` weapon3, `16777216` weapon4,
  `33554432` weapon5, `1<<16` walk bit used by ground accelerate).
- `events.override_view:set(fn)` and `events.override_viewmodel:set(fn)` run every frame with a view
  context: `GetOrigin()`/`SetOrigin(x, y, z)`, `GetAngles()`/`SetAngles(pitch, yaw, roll?)`,
  `GetFOV()`/`SetFOV(fov)`, and for the viewmodel context `GetOffsets()`/`SetOffsets(x, y, z)`. FOV uses
  the verified controller desired FOV and camera service fields, angles write the camera view angles,
  viewmodel FOV and offsets write the verified pawn viewmodel fields; baselines restore when no script
  sets an override. View origin uses the verified pawn view offset and is reset by the game tick; a true
  render view setup override is not supported yet.
- `events.override_viewmodel` viewmodel origin and angles are provided in the context but no verified
  separate viewmodel transform field exists beyond offsets and FOV, so only FOV and offsets are applied.
- `events.aim_fire:set(fn)` runs once for each of your bullets, clicks of your own included:
  `id`, `source`/`source_id` (`rage`, `legit`, `trigger`, `manual`), `tick`, `cmd_number`, `target`
  handle, `target_name`, `hitbox`, `hitgroup`, `target_health`, `hitchance`, `damage`,
  `wall_thickness`, `through_wall`, `backtrack_tick`, `backtrack_fraction` (render tick of the older
  pose that was shot, 0 for the pose on screen), `seed_tick`, `seed`, `cmd_pitch`, `cmd_yaw`,
  `shot_pitch`, `shot_yaw`, aim point `x/y/z`, `inaccuracy`, `spread`, `silent`, `compensated` and
  `plain_shot`.
- `events.aim_ack:set(fn)` runs once the shot log has judged the bullet. It receives the fields of the
  command above (`backtrack_fraction`, `x/y/z`, `inaccuracy`, `spread` and `plain_shot` are not among
  them), with `damage_estimate` for the planned damage, and:
  - `result`: `hit`, `hit_other`, `spread`, `prediction`, `aimed_past`, `rewind`, `wall`, `blocked`,
    `no_damage`, `target_dead`, `we_died`, `not_run` or `unknown`. `detail`: `none`, `tick`,
    `position`, `angle`, `protected`, `no_answer`, `no_impact`, `changed`, `mixed`, `refused`, `late` or `solve`.
  - `hit` (the bullet hurt somebody), `miss`, `headshot`, `timed_out`, server `damage`,
    `dmg_armor`, `health`, `armor`, `weapon`, `hitgroup` (the aimed one on a miss) and
    `aimed_hitgroup`.
  - `impacts` (list of the server impacts), `server_x/y/z` (the first one), `has_server_impact`,
    `has_predicted`, `predicted_hit`, `predicted_fraction` (our client's own trace),
    `world_error`, `angular_error`, `aim_error` (-1 where unknown), `line_error` (degrees),
    `tick_shift` and `eye_error`.
- `events.aim_held:set(fn)` runs when the Ragebot held back a shot for a while: `reason` (such as `low_chance`, `low_damage`, `stopping`),
  `target`, `target_name`, `ticks`, `value` and `need`.
- Structured engine game events use the same `events.<name>:set(fn)` interface and receive a table
  with `name`, `userid`, `attacker`, `assister`, `victim`, `weapon`, `dmg_health`, `dmg_armor`,
  `health`, `armor`, `hitgroup`, `headshot`, `penetrated`, `noscope`, `thrusmoke`, `attacker_blind`,
  `site`, `winner`, `reason`, `team`, `priority`, `entindex`, `x/y/z`, `normal_x/y/z` and `text`.
  Supported names: `player_hurt`, `player_death`, `weapon_fire`, `bullet_impact`, `round_start`,
  `round_end`, `round_freeze_end`, `round_prestart`, `round_poststart`, `round_mvp`, `bomb_planted`,
  `bomb_defused`, `bomb_exploded`, `bomb_beginplant`, `bomb_abortplant`, `bomb_begindefuse`,
  `bomb_abortdefuse`, `bomb_dropped`, `bomb_pickup`, `hegrenade_detonate`, `flashbang_detonate`,
  `smokegrenade_detonate`, `decoy_detonate`, `inferno_startburn`, `inferno_expire`, `player_footstep`,
  `player_blind`, `player_sound`, `item_purchase`, `item_pickup`, `weapon_reload`,
  `weapon_fire_on_empty`, `weapon_zoom`, `player_spawn`, `player_team`, `game_end`, `hostage_rescued`,
  `hostage_killed`, `hostage_pickup`, `break_breakable` and `entity_killed`. A client gets no `player_footstep`;
  steps arrive as `player_sound`, which carries other sounds too. `bullet_impact` x/y/z is where the
  server saw a bullet stop or enter a wall.

## UserCmd handles

`ctx:GetCommand()` (and `ctx.cmd`) returns a UserCmd handle valid only inside the callback. It is a
snapshot of the finished command; writes stage into the early or late script layer for the next command
build.

- Read: `GetCommandNumber()`, `GetTick()`, `GetBaseTick()`, `GetCurtime()`, `GetTickInterval()`,
  `GetRandomSeed()`, `GetButtons()`, `GetViewAngles()` (pitch, yaw, roll), `GetMove()` (forward, side,
  up normalized), `GetMouseDelta()` (dx, dy), `GetSubtickCount()`, `GetSubtick(index)` returning
  `{ button, pressed, when, forward, left, pitch, yaw }`, `GetHistoryCount()` and `GetHistory(index)`.
- Write: `SetButtons(mask)`, `PressButton(mask)`, `ReleaseButton(mask)`, `SetViewAngles(pitch, yaw,
  roll?)`, `SetMove(forward, side, up)` (normalized -1..1), `SetMouseDelta(dx, dy)`.
- Subtick move steps: `AddSubtickStep(table)` where table fields are `button`, `pressed`, `when`
  (0..1), `forward` / `left` (change of the axis, -1..1 camera frame). One button per step, and a
  step alone does not change the button mask. `pitch` and `yaw` are ignored: the step gets the camera
  angle. Steps that move an axis (`forward`, `left` or a direction key) are dropped while a feature or `SetMove` moves the player. Up to 8 staged steps; returns the staged index or `nil, reason`.
  `RemoveSubtickStep(index)`, `ClearSubtickSteps()` (script-staged steps) and
  `ClearGameSubtickSteps()` (leave out the game's own steps in every build of the next command)
  modify the staged list; `GetStagedSubtickCount()` returns its size.
- History entries: `GetHistory(index)` returns an `InputHistoryEntry` handle valid for the callback:
  `GetIndex()`, `GetViewAngles()`, `SetViewAngles(pitch, yaw, roll?)` (stages a history view angle
  override for the next command's entry index), `GetPlayerTick()`, `GetPlayerFraction()`,
  `GetRenderTick()`, `GetRenderFraction()`, `GetFrameNumber()` and `GetTargetIndex()`.

## `ragebot`

- `ragebot.GetState()` returns the current combat state: `aim_enabled`, `legit_enabled`, `has_target`,
  `target` handle, `target_name`, `damage`, `hitchance`, `through_wall`, `wall_thickness`,
  `target_health`, `firing`, `trigger_fire`, `manual_fire`, `silent`, `compensated`, `hitbox`,
  `hitgroup`, `backtrack_tick`, `seed_tick`, `tick`, `cmd_pitch`, `cmd_yaw`, `shot_pitch`, `shot_yaw`,
  anti-aim `aa_enabled`, `aa_active`, `aa_pitch`, `aa_yaw`, `hide_shots`, and a `quick_peek` table
  with the movement quick peek state.
  With Ragebot on `has_target` is also true while the hit chance is still too low to shoot; `hitchance`
  (percent) and `damage` are those of the chosen point.
  `aim_enabled` and `legit_enabled` are those of the gun in hand (never both true) and false without
  a pawn; `IsAiming()` follows them.
- `ragebot.GetTarget()` returns the same combat fields. `ragebot.GetAntiAim()` returns the anti-aim
  fields. `ragebot.GetQuickPeek()` returns `{ enabled, active, returning, jumped, distance, x, y, z,
  peek_x, peek_y, peek_z }`; `jumped` is always false. `ragebot.IsAiming()` reports an active aimbot with a target.

## `simulation`

Cloned prediction objects; all reads use the current snapshot and never write game state directly.

- `simulation.Player(entity_or_id?)` clones a snapshot player (nil or 0 clones the local player) and
  returns nil, reason when missing. Methods: `GetOrigin/SetOrigin`, `GetVelocity/SetVelocity`,
  `GetEyePosition`, `GetEyeAngles/SetEyeAngles`, `GetHealth/SetHealth`, `GetArmor`, `GetTeam`,
  `GetFlags/SetFlags`, `GetDuck/SetDuck`, `IsAlive`, `GetId`, `GetWeapon()`, `ToTable()`.
- `simulation.Weapon(player_or_id?)` clones the player's active weapon (nil uses the local weapon) into
  a `SimWeapon` with `name`, `valid`, `melee`, `def_index`, `clip`, `reserve`, `weapon_group`,
  `damage`, `headshot_multiplier`, `armor_ratio`, `penetration`, `range`, `range_modifier`, `spread`,
  `inaccuracy`, `cycle_time`, `throw_velocity`, `max_speed`, `accurate_speed`, `max_speed_mode_0`, `max_speed_mode_1`, `recoil_index` and `zoom_levels` fields.
  Methods: `GetName()`, `PredictDamage(hitgroup?, distance?, armor?, helmet?, team?)` using the
  game's ballistic damage model, `GetSpread(seed, bullets?)` using the deterministic spread model,
  `ToTable()`.
- `simulation.Movement(player_or_id?)` clones origin, velocity, flags, duck and eye state into a
  movement predictor. Methods: `GetOrigin/SetOrigin`, `GetVelocity/SetVelocity`, `GetFlags/SetFlags`,
  `GetDuck/SetDuck`, `GetMaxSpeed/SetMaxSpeed`, `Step(forward, side, yaw, jump?, duck?, ticks?,
  use_world_trace?)` (`side` is positive to the left) stepping the 64 Hz Source movement model (ground friction, accelerate, gravity,
  jump speed, optional 32x72 player hull world trace) and returning the new state table. It starts with
  the top speed of the player's weapon (250 without one). With the trace it slides along walls, follows
  a floor up to 18 units down and falls off a ledge; it does not step up.
- `simulation.Grenade(kind, origin, velocity?)` creates a projectile predictor using CS2
  grenade physics (`he`, `flash`, `smoke`, `molotov`, `decoy`, `inferno`). Methods: `SetKind/GetKind`,
  `SetOrigin/GetOrigin`, `SetVelocity/GetVelocity`, `Simulate(opts?)` (opts `molotov_fuse`, `gravity`,
  `max_velocity`) returning `{ ran, points, bounces, x, y, z, detonation_x/y/z, detonation_time,
  exploded, settled, impact }` and `GetLastResult()`, `GetDetonation()`, `DamageAt(target, armor?,
  opts?)` where target is a player/entity table or point table and opts are `armor`, `armor_ratio`,
  `radius`, `damage`.
- `simulation.GrenadeDamage(kind, detonation, target, armor?, opts?)` returns HE damage at the target
  from a detonation point (0 for non-HE kinds). The game measures to the eye: a player stands for theirs,
  a point has to be the eye. `simulation.FlashDuration(kind, detonation, target,
  opts?)` returns the flash duration (`opts.radius`, `opts.max_duration`).

## Navigation

`nav.IsLoaded()` returns whether a navigation mesh is available, `nav.Map()` the loaded map name,
`nav.Snap(point)` the nearest nav point, `nav.GetDistance(a, b)` the nav path distance and
`nav.FindPath(a, b)` the path points. CS2 map archives contain `maps/<map>.nav` (VPK v2 embedded
archive), but the version `0x24` binary layout is not mapped yet; `nav.IsLoaded()` returns false and the
query functions return `nil, reason` without placeholder switches.

## Examples

`examples/status_overlay.lua` draws a live status panel with health bars and round state.
`examples/player_probe.lua` logs player and weapon details from the console.
`examples/hud_theme.lua` builds a UI card that drives HUD window visibility, opacity and title,
and saves the result as a config.
`examples/network_config.lua` reads `cs2.network.Stats()` and `cs2.status.Summary()`, runs game
commands and exports a config to `scripts/data`.
`examples/render_showcase.lua` demonstrates images, SVG, GIF, game textures, fonts, gradients,
rounded shapes, shadows, glow, arcs, capsules, clip/transform stacks, backdrop blur, an HLSL shader
and projection.
`examples/esp_showcase.lua` registers script text, bar and item layers and script indicators with
an icon image toggle.
`examples/indicator_showcase.lua` shows text, lines and spinner indicator handles.
`examples/ui_showcase.lua` creates a group with every control type and a sidebar tab for it.
`examples/data_showcase.lua` exercises event log lines, WAV playback, the particle status stub,
`database`, `json` and `clipboard`.
`examples/events_showcase.lua` logs `world_changed`, `shutdown` and an own event.
`ui.create` groups show in the script's own view on the Scripts page, and in its sidebar tab after `ui.tab`.
Copy a script into `Documents\CS2\.pyrodisc\scripts` and load it from the Scripts page.

## Console and engine pages

- The engine Lua console on the Scripts page runs Lua and its own commands only.
- The HUD windows card in Settings controls the banner settings and every overlay window (show/hide,
  opacity, rows, title, reset).
- Config saves, loads, exports and imports menu settings, hotkeys and HUD window state through the engine Config page or `cs2.config`.
