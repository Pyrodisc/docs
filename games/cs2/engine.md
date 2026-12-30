# CS2 engine and runtime

The shared engine libraries, json, database, clipboard, globals, engine, input, schema, netchan, console and logging.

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

## `netchan`

- `stats()` returns `send_hook`, `transmit_hook`, `send_calls`, `transmit_calls`, `delayed`, `fake_latency_ms`, `observed`,
  `sent`, `received`, `sent_bytes` and `received_bytes`.
- `decode_net(id, payload)` and `decode_user_message(type, payload)` decode protobuf payloads
  with the catalog schemas and return a text description.
- `message_name(id)` and `user_message_name(type)` resolve catalog names.
- `net_count()` and `user_count()` return catalog counts.
- Native receive capture and send splice are active; Lua `on_message` and send/filter bindings are not exposed.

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
