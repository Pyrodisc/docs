# CS2 events

Own events, the lifecycle events, gameplay hooks and the user command handles.

## Own events

After `cs2.extend()`, `events.fire(name, data)` sends one value (anything `json.encode` takes) to every
script that listens with `events.custom(name):set(function(data) ... end)`, the sender included;
`:unset(fn)` removes it. A name is 1 to 64 letters, digits, `_`, `.` or `-`. Own events are apart from
game and engine events: firing `player_death` reaches `events.custom("player_death")` only. They arrive
on the next frame, each handler gets its own copy, and an error in one handler leaves the others
running (the script with the error is unloaded, as for every event). `fire` returns true, or nil and a
message: over 64 KiB, or 256 events already waiting.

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
