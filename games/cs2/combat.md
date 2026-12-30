# CS2 combat and simulation

Trace queries, the Ragebot state, movement and grenade simulation, and navigation.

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
