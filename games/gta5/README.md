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

## Libraries

| Page | What it has |
|---|---|
| [natives.md](natives.md) | Calling game natives, argument and return types, and native info |
| [scripts.md](scripts.md) | Script globals and locals, script state and players |
| [stats.md](stats.md) | Stats, tunables and transactions |
| [examples/](examples/) | Complete example scripts to copy and load |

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
