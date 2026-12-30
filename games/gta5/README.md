# Lua scripting for GTA5

Write your own features in Lua and load them from the **Scripts** page of the menu. Scripts run on LuaJIT (rolling, Lua 5.1 syntax with the `bit` library) inside the game.

Put `.lua` files in `Documents\GTA5\.pyrodisc\scripts\`. The **Scripts** page lists every script as a row with its last modified and last loaded time and a compact **Load** / **Stop** button. Double-click a script's name to rename it (Enter confirms, Escape cancels). Search and sort (last loaded, last modified, name, running first) sit above the list, the plus button creates a script, and the file and terminal buttons open the editor and the Lua console. Each row has icons for delete, autoload (the script loads at start) and the editor, plus a settings icon that fades in only while the script is loaded and has UI of its own. The settings icon opens the script's own page inside the menu and shows only the groups the script defines, under a breadcrumb **Scripts / name**. Deleted scripts move to **Recently deleted** (bottom right) and can be restored for 7 days. Everything a script prints, every error with its stack trace and the load / unload messages go to the **Lua console**.

## Getting started

```lua
print("hello from lua")

local group = ui.create("Hello", "sliders")
local enabled = group:switch("Show text", true)
local size = group:slider("Size", 10, 40, 18, "%d")

events.render:set(function()
	if not enabled:get() then return end
	local screen = render.screen_size()
	render.text(size:get(), vector(screen.x * 0.5, 40, 0), color(255, 255, 255), "co", "hello from lua")
end)
```

Save it as `hello.lua`, load it, and the page shows a "Hello" card with the two controls. Their values are saved per script and come back on the next load.

GTA5 adds one global, `gta`, next to the engine's `ui`, `events`, `vector` and the rest.

## Threading: why most calls wait

Lua runs on the render thread. Natives, script globals and locals, stats and the player list may only
be touched on the game's script thread. So every `gta` call that needs the game is queued:

1. The call is recorded (arguments are checked right away, so a wrong argument raises at the call).
2. Once per frame, before the engine's `tick` event, everything queued goes to the script thread as one
   job. At most one batch is in flight; calls made meanwhile go in the next one.
3. The script thread runs the calls in the order they were made, then the results come back on a later
   frame and resume the waiting job or call the callback.

A round trip is about one to two frames. Writes (`set_*`, `stats.set_*`, `gta.notify`) are queued the
same way but nobody waits for them; a later read in the same script sees the write, because calls
run in order. If the game does not run the batch for 30 s (loading screen, script thread stalled), the
waiting calls are resumed with no values (`nil`).

There are two ways to get a result:

- **Jobs:** inside `gta.run(function() ... end)` a call simply returns its result (the job is a
  coroutine that sleeps until the script thread answers).
- **Callbacks:** outside a job, pass a function as the last argument; it is called with the result.

Calling a waiting function outside a job without a callback is an error that says so.

```lua
gta.run(function()
	local me = gta.self()
	gta.notify("Hello " .. me.name .. ", health " .. me.health)
	while true do
		local wanted = gta.natives.PLAYER.GET_PLAYER_WANTED_LEVEL(me.id)
		if wanted > 0 then gta.natives.CLEAR_PLAYER_WANTED_LEVEL(me.id) end
		gta.yield(500)
	end
end)

gta.players(function(list) print(#list .. " players") end)
```

An error inside a job, a callback or an event handler is reported in the script console with its
traceback and stops the script, like any other script error.

## Jobs

- `gta.run(fn, ...) -> job`: starts `fn(...)` as a job right away; it runs until its first wait.
- `gta.yield(ms)` / `gta.sleep(ms)`: inside a job, wait at least `ms` milliseconds (0 or none: the next
  frame).
- `gta.in_job() -> bool`
- `gta.now() -> ms`: milliseconds from the system clock.

A job that never waits blocks the frame like any other Lua code. Jobs end when their function returns
and are dropped when the script stops.

## Events

- `gta.on(name, fn)`, `gta.off(name, fn)`; the same function is added once.
- `player_join(id, name)`, `player_leave(id, name)`: a player got or lost a physical index in the
  session (the local player too).
- `session_start()`, `session_end()`: the network player manager starts or shuts down (joining or
  leaving an online session).
- `chat_message(sender, text)`: another player sent a chat message.

Events arrive on the frame after they happen, in order, to every script loaded at that moment. Use the
engine's own `events.tick`, `events.shutdown`, etc. for everything else.

## Natives

- `gta.natives.NAME(...)` or `gta.natives.NAMESPACE.NAME(...)`: waiting call (job only).
- `gta.native(name, ...)`: the same by name string; `name` may be `"NAME"`, `"NS.NAME"` or the documented hash as a
  hex string. Names ignore case.
- `gta.native_async(callback, name, ...)`: callback form (`callback` may be `nil` to fire and forget).
- `gta.native_info(name) -> index, args, ret, hash, name` or `nil`: the signature the library uses.

Each native's argument and return types come from the game's native table (6720 natives), so numbers
are converted to the right type:

| Signature | Lua argument | After the call |
| --- | --- | --- |
| `int`, entity handles (`Ped`, `Vehicle`, ...) | number (a boolean counts as 0/1) | |
| `float` | number | |
| `BOOL` | boolean or number | |
| `Hash` | number, or a string that is hashed with joaat | |
| `const char*` | string or nil | |
| `int*`, `Any*`, handle pointers | nil (0), a number, or a table of 1 to 64 numbers | returned |
| `BOOL*` | nil or a boolean | returned |
| `float*` | nil or a number | returned |
| `Vector3*` | nil or a vector | returned |
| `char*` (out buffer) | nil or a string (at most 511 chars) | returned |

Results: the native's return value first (none for `void`), then one value per pointer argument, in
argument order. A pointer argument given as a table returns a new table of the same length (the
script-event and data-struct pattern: `gta.buffer(n)` makes a table of `n` zeros). Slot values come
back as 32-bit signed numbers unless the upper half is used. `Vector3` returns are `vector` objects.
A string return is `nil` for a null pointer.

```lua
gta.run(function()
	local ped = gta.natives.PLAYER.PLAYER_PED_ID()
	local found, z = gta.natives.MISC.GET_GROUND_Z_FOR_3D_COORD(100, 200, 1000, nil, false, false)
	local pos = gta.natives.ENTITY.GET_ENTITY_COORDS(ped, true)
	local model = gta.joaat("adder")
	gta.natives.STREAMING.REQUEST_MODEL(model)
	while not gta.natives.STREAMING.HAS_MODEL_LOADED(model) do gta.yield() end
end)
```

Natives that need a script context of their own (e.g. a few `NETWORK` natives) behave as they do from
the menu's own script jobs. Lua numbers are doubles, so 64-bit values (`Any` pointers returned as `p`)
lose precision above 2^53.

## Script globals and locals

The same slot math as Debug > Globals / Locals, including the stack and global block bounds.

- `gta.global(index) -> var`
- `gta.script_local(script, index) -> var`; `script` is a name (`"freemode"`) or a joaat hash.
- `var:at(offset)`: `index + offset`. `var:at(offset, size)`: `index + 1 + offset * size` (array
  element), both return a new var.
- `var:get_int()`, `get_int64`, `get_float`, `get_bool`, `get_string`, `get_vector` (alias
  `get_vector3`): waiting calls; `nil` when the slot is out of reach (block not loaded, script not
  running).
- `var:set_int(v)`, `set_int64`, `set_float`, `set_bool`, `set_string`, `set_vector(vec)` or
  `set_vector(x, y, z)`: queued writes, return the var. A write to an unreachable slot is dropped.
- `var:get(type, callback)`, `var:set(type, ...)` with `type` one of `int`, `int64`, `float`, `bool`,
  `string`, `vector`.
- Getters take an optional trailing callback.

```lua
local tunables = gta.global(262145)
tunables:at(1):get_int(function(v) print("tunable 1:", v) end)
```

## Scripts

- `gta.script_running(name_or_hash, callback?) -> bool`

## Players

- `gta.players(callback?) -> { player, ... }`: every player the menu tracks in the online session
  (outside a session the list can be empty; use `gta.self`).
- `gta.player(id, callback?) -> player` or `nil`
- `gta.self(callback?) -> player`: the local player (works in Story Mode).

A player is a table: `id`, `name`, `is_local`, `is_host`, `ped` (0 if the ped does not exist),
`vehicle` (0 if not in one), `position` (vector), `heading`, `health`, `rid`, `rank`, `money`,
`latency` (milliseconds), `is_modder`. It is a snapshot from the moment the call ran. IP addresses
and other network addresses are never exposed to scripts.

## Stats

As Recovery uses it, a name starting with `MPX_` is rewritten to the active character (`MP0_` / `MP1_`),
other names are used as is.

- `gta.stats.get_int(name)`, `get_float`, `get_bool`, `get_string`: waiting calls.
- `gta.stats.set_int(name, v)`, `set_float`, `set_bool`, `set_string`: queued writes.
- `gta.stats.get_packed_int(index)`, `get_packed_bool(index)`, `set_packed_int(index, v)`,
  `set_packed_bool(index, v)`
- `gta.stats.get_masked_int(name, offset, bits)`, `set_masked_int(name, value, offset, bits)`,
  `get_masked_bool(name, offset)`, `set_masked_bool(name, offset, value)`

Stat writes reach the game's servers online; use them as carefully as Recovery.

## Tunables

The tunables table (built once per session from the game's tunables registration). The first argument
is the tunable's name (hashed with joaat) or its hash.

- `gta.tunables.get_int(name)`, `get_float`, `get_bool`: waiting calls; `nil` while the table is not
  built or for an unknown name.
- `gta.tunables.set_int(name, v)`, `set_float`, `set_bool`: queued writes, dropped when unknown.

## Transactions

> **Ban risk:** these are real GTA Online network-shop (money and item) transactions that reach
> Rockstar's servers. A wrong item, price or category can get the account flagged or banned; use a
> character you can afford to lose.

The `gta.transactions` functions follow the Recovery page's transactions. Transactions are always for
the local player. Category,
action and item arguments are names (hashed with joaat, e.g. `"CATEGORY_SERVICE"`,
`"NET_SHOP_ACTION_SPEND"`, `"SERVICE_EARN_..."`) or hashes.

- `gta.transactions.can_use_transactions(callback?) -> bool` (alias `can_use`): the shop catalog is
  loaded (`NET_GAMESERVER_CATALOG_IS_VALID`). Waiting call.
- `gta.transactions.create_basket(category, action) -> basket`: immediate, nothing is sent yet.
- `basket:add_item(primary, secondary, value, stat_value, quantity) -> basket`: immediate. `secondary`
  may be `nil` (0); `value` is the price; `quantity` at least 1; at most 16 items per basket.
- `basket:run(callback?) -> ok, reason, status`: waiting call. Starts the basket checkout as
  `shop_controller` and waits up to 30 s for the server's answer.
- `gta.transactions.run_service(category, action, item, value, callback?) -> ok, reason`: waiting call.
  Starts a service transaction; `category` must be `CATEGORY_SERVICE`, `CATEGORY_SERVICE_WITH_LIMIT`
  or `CATEGORY_SERVICE_WITH_THRESHOLD`, `action` `NET_SHOP_ACTION_EARN` or `NET_SHOP_ACTION_SPEND`.
  As in YimMenuV2 it is not followed: `ok` means the checkout started.

Checks, as on the Recovery page: the debug and bonus earn services (`SERVICE_EARN_DEBUG`,
`SERVICE_EARN_JBONUS*`, `SERVICE_EARN_EVOLVE`, `SERVICE_EARN_IMPULSE`) raise an error at the call,
in a basket too; before anything is sent every item must be in the catalog, and an earn service's
value may not exceed the item's catalog price.

The results: `ok` is `true` or `false` (`nil` if the batch never ran, see Threading), `reason` one of

| reason | meaning |
| --- | --- |
| `complete` | basket: the server accepted it (`ok` true) |
| `started` | service: the checkout started (`ok` true) |
| `catalog_not_valid` | the catalog is not loaded (not online yet) |
| `item_not_found` | an item is not in the catalog |
| `price_above_max` | an earn service's value is above its catalog price |
| `no_shop_controller` | the `shop_controller` script is not running |
| `basket_start_failed`, `add_item_failed`, `service_start_failed`, `checkout_failed` | the game refused that step |
| `not_running` | the basket did not start running after checkout |
| `failed` | the server refused the basket |
| `timeout` | still pending after 30 s |
| `out_of_memory` | |

and `status` the basket's status number when it was followed (3 done, 0/1 pending, others failed).
The wait does not hold up other calls: the checkout starts in the normal batch and a script-thread
loop follows it, so other `gta` calls keep answering while a basket is pending.

The names and prices below are placeholders: check a real item, its category and price on
Recovery > Transactions first (inventory categories take the inventory slot as the primary item).

```lua
local CATEGORY, ITEM, PRICE = "CATEGORY_WEAPON", "SOME_CATALOG_ITEM", 100
local SERVICE, COST = "SOME_SPEND_SERVICE", 500

gta.run(function()
	if not gta.transactions.can_use() then return gta.notify("Catalog not loaded", nil, "error") end
	local basket = gta.transactions.create_basket(CATEGORY, "NET_SHOP_ACTION_BUY_ITEM")
	basket:add_item(ITEM, nil, PRICE, 0, 1)
	local ok, reason, status = basket:run()
	print("basket", ok, reason, status)
end)

gta.transactions.run_service("CATEGORY_SERVICE", "NET_SHOP_ACTION_SPEND", SERVICE, COST,
	function(ok, reason) print("service", ok, reason) end)
```

## Misc

- `gta.notify(text, title?, kind?)`: a menu toast; `kind` is `"info"` (default), `"success"` or
  `"error"`.
- `gta.joaat(text) -> hash` (signed 32-bit, as natives return it); immediate, no wait.
- `gta.buffer(n) -> table` of `n` zeros (1 to 64), for pointer arguments.

## Limits

- At most 4096 calls queued at once per frame (all scripts together); more raises an error.
- One native takes at most 32 arguments; a pointer argument holds 64 slots of 8 bytes.
- A returned string is cut at 4096 bytes.

## Differences from YimMenuV2's Lua API

YimMenuV2 runs Lua 5.4 on the script thread and calls natives synchronously; here Lua stays on the
render thread, so game calls wait (jobs or callbacks) instead. Left out: script patches, script functions and script pointers, raw memory and pointer access, the
network library (script events, script host, session joins), player actions on others, entity object
wrappers (use natives) and `run_as_script`.
