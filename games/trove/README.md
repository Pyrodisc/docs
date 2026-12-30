# Lua scripting

Write your own features in Lua and load them from the **Scripts** page of the menu. Scripts run on LuaJIT (rolling, Lua 5.1 syntax with the `bit` library) inside the game.

Put `.lua` files in `Documents\Trove\.pyrodisc\scripts\`. The **Scripts** page lists every script as a row with its last modified and last loaded time and a compact **Load** / **Stop** button. Double-click a script's name to rename it (Enter confirms, Escape cancels). Search and sort (last loaded, last modified, name, running first) sit above the list, the plus button creates a script, and the file and terminal buttons open the editor and the Lua console. Each row has icons for delete, autoload (the script loads at start) and the editor, plus a settings icon that fades in only while the script is loaded and has UI of its own. The settings icon opens the script's own page inside the menu (with the same slide and fade as a tab change) and shows only the groups the script defines, under a breadcrumb **Scripts / name** (click *Scripts* or the Scripts tab to go back). Rows slide when the sort or search changes and fade in when they appear. Deleted scripts move to **Recently deleted** (bottom right) and can be restored for 7 days. **Information** shows the engine state and has **Refresh** and **Open folder**. Everything a script prints, every error with its stack trace and the load / unload messages go to the **Lua console**.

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

## Libraries

| Page | What it has |
|---|---|
| [globals](globals.md) | `print`, `require`, `load`, `loadstring` |
| [events](events.md) | `events.render`, `tick`, `chat_message`, `net_recv`, ... |
| [ui](ui.md) | `ui.create`, switches, sliders, combos, inputs, colors, buttons |
| [render](render.md) | drawing on the screen, world to screen |
| [entity](entity.md) | players, enemies and other entities from the network state |
| [network](network.md) | send any NetEvent, parameter builders |
| [chat](chat.md) | print, send, whisper, run a chat command |
| [menu](menu.md) | read and write the settings of the menu |
| [files](files.md) | read and write files in the script data folder |
| [common](common.md) | time, keys, notifications |
| [vector](vector.md) | `vector` type |
| [color](color.md) | `color` type |

Examples are in [examples/](examples/).

## How scripts run

- Every script has its own Lua state and its own heap, capped at 128 MB. Scripts cannot see each other's globals.
- Everything runs on the render thread, so callbacks must return quickly. A call into a script that does not return within 2 seconds is stopped with an error, which unloads the script. Time spent inside one native function is not interrupted.
- A script set to autoload whose load never finished (the game froze or closed during it) is skipped at later starts until you load it by hand.
- A callback that throws writes the error to the log (with a traceback) and the script is unloaded right after. A script that throws while loading does not load.
- `events.render` is the only place the drawing functions work. Called anywhere else they do nothing.
- Unloading a script runs `events.shutdown` first.

## Script editor

The file icon in a script's row (or the Editor button) opens an in-game editor with tabs, syntax highlighting, find and a live syntax check; Ctrl+S saves and Ctrl+Enter saves and reloads. See [editor.md](editor.md).

## Lua console

One console for all scripts. Each line is tagged with its script and colored by kind (print, info, error, your input, results). Pick **All scripts** or one script in the filter, search the lines, select text by dragging over it (character precise, across lines; double click a word, triple click a line, Ctrl+A all, Ctrl+C or the copy button copies the selection, or all shown lines when nothing is selected), clear it, and resize the window from its edges. The last 1000 lines are kept.

Type into the input at the bottom (Up / Down walks the history):

| Input | Does |
| --- | --- |
| `help` | lists the commands |
| `list` | every script and whether it is running, failed or stopped |
| `load` / `unload` / `reload [script]` | act on a script (`.lua` is optional; with no name, the script picked in the filter) |
| `clear` | clears the shown lines (all, or the picked script's) |
| `echo <text>` | prints a line |
| `lua <code>` | runs Lua in the picked script |
| anything else | runs as Lua in the picked script; an expression prints its value (`player.health()`, `x + 1`) |

Lua runs in the script's own state, so its globals and libraries are there. With the filter on **All scripts** it runs in the only loaded script, and asks you to pick one when several are loaded. An error prints with a traceback and does not stop the script.

## Sandbox

Scripts get `base`, `string`, `table`, `math` and `bit`. There is no `io`, `os`, `debug`, `package` or `ffi`, and no `dofile`, `loadfile` or `string.dump`. `load` and `loadstring` refuse bytecode, and so does the loader. `require("name")` loads `name.lua` from the scripts folder (`require("lib.util")` loads `lib/util.lua`). File access goes through [files](files.md), which is confined to the `data` folder inside it.

The JIT compiler is compiled out: scripts run on the LuaJIT interpreter, which is plenty for UI and drawing scripts, and the `jit` library does not exist.

## Where things are saved

All under `Documents\Trove\.pyrodisc\scripts\`.

| File | Content |
|---|---|
| `scripts.cfg` | The autoload list and load times |
| `config\<script>.cfg` | values of the script's UI elements, keyed by `group title/label` |
| `data\` | what scripts write with `files.write` |
| `.deleted\` | deleted scripts, kept for 7 days |

Renaming an element's label or its group title resets its saved value.
