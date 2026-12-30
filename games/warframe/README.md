# Lua scripting for Warframe

Write your own features in Lua and load them from the **Scripts** page of the menu. Scripts run on LuaJIT (rolling, Lua 5.1 syntax with the `bit` library) inside the game.

The engine owns the script storage, editor, console and the common libraries. Warframe adds the game library (`game` table and the native mappings the prelude wraps), event forwarding and the game command registry. It exposes state snapshots as well as feature operations: aim lock, cast, fire, reload, teleport, pickup collection, revive, mission helpers, credits, XP, item command, chat and whisper sends, raw network send, packet tools and feature statistics.

## Scripts and console

Scripts live in `Documents\Warframe\.pyrodisc\scripts\`. Use the Scripts page to refresh, create, edit, run, unload and autoload `.lua` files. The Lua console runs `help`, `list`, `load`, `unload`, `reload`, `clear`, `echo`, `lua` and any other input as Lua in the selected script. Per-script UI values are saved under `.pyrodisc\scripts\config\`, sandbox file access under `.pyrodisc\scripts\data\`, and autoload state in `scripts.cfg`.

Scripts get `base`, `string`, `table`, `math` and `bit`; bytecode, `io`, `os`, `debug`, `package`, `ffi`, `dofile` and `loadfile` are unavailable.

## Libraries

| Page | What it has |
|---|---|
| [engine.md](engine.md) | The engine prelude tables and events Warframe maps |
| [game.md](game.md) | The Warframe `game` table: state snapshots and feature operations |
| [commands.md](commands.md) | The game command reference |
| [examples/](examples/) | Complete example scripts to copy and load |

## Examples

Examples are in [examples/](examples/):

| Example | What it shows |
|---|---|
| [hello_status.lua](examples/hello_status.lua) | `game.info()` and `game.player()` |
| [feature_control.lua](examples/feature_control.lua) | F8-triggered ability cast, teleport and feature counters |
| [entity_chat.lua](examples/entity_chat.lua) | Chat capture and drawing entity names in `events.render` |
| [net_log.lua](examples/net_log.lua) | Logging decoded network messages |
