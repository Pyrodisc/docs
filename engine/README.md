# Shared engine libraries

Every Pyrodisc game runs Lua scripts on the same engine libraries. Where a game extends or replaces one, its own guide says so.

| Page | What it has |
|---|---|
| [globals](globals.md) | `print`, `require`, `load`, `loadstring` |
| [ui](ui.md) | `ui.create`, `ui.tab`, switches, sliders, combos, inputs, colors, buttons |
| [render](render.md) | drawing on the screen, world to screen |
| [menu](menu.md) | read and write the settings of the menu |
| [files](files.md) | read and write files in the script data folder |
| [common](common.md) | time, keys, notifications |
| [vector](vector.md) | `vector` type |
| [color](color.md) | `color` type |
| [Script editor](editor.md) | the in-game editor and its keys |

Events and network libraries are documented with each game's bindings: [Trove events](../games/trove/events.md), [CS2 events](../games/cs2/events.md) and [Warframe engine](../games/warframe/engine.md). The general event API (`events.render`, `events.tick`, `events.NAME:set`, `events.NAME:unset`) is the same in every game.
