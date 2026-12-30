# Lua scripting for CS2

Write your own features in Lua and load them from the **Scripts** page of the menu. Scripts run on LuaJIT (rolling, Lua 5.1 syntax with the `bit` library) inside the game.

Put `.lua` files in `Documents\CS2\.pyrodisc\scripts\`. The **Scripts** page lists every script as a row with its last modified and last loaded time and a compact **Load** / **Stop** button. Double-click a script's name to rename it (Enter confirms, Escape cancels). Search and sort (last loaded, last modified, name, running first) sit above the list, the plus button creates a script, and the file and terminal buttons open the editor and the Lua console. Each row has icons for delete, autoload (the script loads at start) and the editor, plus a settings icon that fades in only while the script is loaded and has UI of its own. The settings icon opens the script's own page inside the menu and shows only the groups the script defines, under a breadcrumb **Scripts / name**. Deleted scripts move to **Recently deleted** (bottom right) and can be restored for 7 days. Everything a script prints, every error with its stack trace and the load / unload messages go to the **Lua console**.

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

CS2 adds its own globals and namespaces on top of the engine libraries. Call `cs2.extend()` once at the top of a script that uses the additions to `render`, `events` and `entity`.

## Libraries

| Page | What it has |
|---|---|
| [entity.md](entity.md) | Entity tables, `cs2.entity`, `cs2.events`, `cs2.chat`, `cs2.inventory`, `cs2.weapon_profiles`, `cs2.usermessage`, `cs2.map`, `cs2.status`, `cs2.network`, `cs2.lineup` |
| [events.md](events.md) | Own events, lifecycle, gameplay hooks and `UserCmd` handles |
| [engine.md](engine.md) | Engine libraries, `json`, `database`, `clipboard`, `globals`, `engine`, `input`, `schema`, `netchan`, `console`, logging, sounds, particles |
| [render.md](render.md) | Rendering resources, draw helpers, projection helpers, ESP layers and indicators |
| [ui.md](ui.md) | Menu and UI scripting, `panorama`, `cs2.hud`, `cs2.config`, `cs2.keybinds`, `cs2.banner`, `cs2.screenshot`, `cs2.commands` |
| [combat.md](combat.md) | `trace`, `ragebot`, `simulation`, navigation |
| [examples/](examples/) | Complete example scripts to copy and load |

## How scripts run

- Every script has its own Lua state and its own heap, capped at 128 MB. Scripts cannot see each other's globals.
- Everything runs on the render thread, so callbacks must return quickly. A call into a script that does not return within 2 seconds is stopped with an error, which unloads the script. Time spent inside one native function is not interrupted.
- A script set to autoload whose load never finished (the game froze or closed during it) is skipped at later starts until you load it by hand.
- A callback that throws writes the error to the log (with a traceback) and the script is unloaded right after. A script that throws while loading does not load.
- `events.render` is the only place the drawing functions work. Called anywhere else they do nothing.
- Unloading a script runs `events.shutdown` first.

## Script editor

The file icon in a script's row opens an in-game editor with tabs, syntax highlighting, find and a live syntax check; Ctrl+S saves and Ctrl+Enter saves and reloads.

## Lua console

One console for all scripts. Each line is tagged with its script and colored by kind. Pick **All scripts** or one script in the filter, search the lines, clear it, or resize the window from its edges. The last 1000 lines are kept.

Type into the input at the bottom (Up / Down walks the history):

| Input | Does |
| --- | --- |
| `help` | lists the commands |
| `list` | every script and whether it is running, failed or stopped |
| `load` / `unload` / `reload [script]` | act on a script (`.lua` is optional; with no name, the script picked in the filter) |
| `clear` | clears the shown lines |
| `echo <text>` | prints a line |
| `lua <code>` | runs Lua in the picked script |
| anything else | runs as Lua in the picked script; an expression prints its value |

## Sandbox

Scripts get `base`, `string`, `table`, `math` and `bit`. There is no `io`, `os`, `debug`, `package` or `ffi`, and no `dofile`, `loadfile` or `string.dump`. `load` and `loadstring` refuse bytecode, and so does the loader. `require("name")` loads `name.lua` from the scripts folder (`require("lib.util")` loads `lib/util.lua`). File access goes through `files`, which is confined to the `data` folder inside it.

The JIT compiler is compiled out: scripts run on the LuaJIT interpreter, which is plenty for UI and drawing scripts, and the `jit` library does not exist.

## Where things are saved

All under `Documents\CS2\.pyrodisc\scripts\`.

| File | Content |
|---|---|
| `scripts.cfg` | The autoload list |
| `config\<script>.cfg` | values of the script's UI elements, keyed by `group title/label` |
| `data\` | what scripts write with `files.write` |

Renaming an element's label or its group title resets its saved value.
