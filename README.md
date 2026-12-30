<div align="center">

<a href="https://docs.pyrodisc.one">
  <img src="assets/logo.png" alt="Pyrodisc" width="120" height="120">
</a>

# Pyrodisc Docs

**The Lua scripting API for Trove, CS2, Warframe and GTA5, example scripts and the Pyrodisc API guides**

Everything a script author needs: how scripts run, every library, event and type, and complete scripts to copy.

<br>

[![Docs](https://img.shields.io/badge/Docs-docs.pyrodisc.one-8f8fff?style=for-the-badge&labelColor=14141a)](https://docs.pyrodisc.one)
[![Website](https://img.shields.io/badge/Website-pyrodisc.one-8f8fff?style=for-the-badge&labelColor=14141a)](https://www.pyrodisc.one)
[![Help](https://img.shields.io/badge/Help-help.pyrodisc.one-8f8fff?style=for-the-badge&labelColor=14141a)](https://help.pyrodisc.one)
[![Discord](https://img.shields.io/badge/Discord-Join%20us-8f8fff?style=for-the-badge&logo=discord&logoColor=white&labelColor=14141a)](https://discord.gg/MpgUcSdNH6)

</div>

<br>

## What is here

<table>
  <tr>
    <td width="50%" valign="top">
      <h3><a href="games/trove/README.md">Lua scripting for Trove</a></h3>
      <p>The guide to start with: where scripts go, how they are loaded and run, the sandbox, the script editor and the Lua console.</p>
      <p><sub><a href="games/trove/README.md">trove/README.md</a></sub></p>
    </td>
    <td width="50%" valign="top">
      <h3><a href="games/cs2/README.md">Lua scripting for CS2</a></h3>
      <p>The CS2 guide and the full bindings reference: entities, events, trace, simulation, rendering and more.</p>
      <p><sub><a href="games/cs2/README.md">cs2/README.md</a>, <a href="games/cs2/">cs2/</a></sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3><a href="games/warframe/README.md">Lua scripting for Warframe</a></h3>
      <p>The Warframe guide: the <code>game</code> table, event forwarding, feature operations and the game commands.</p>
      <p><sub><a href="games/warframe/README.md">warframe/README.md</a></sub></p>
    </td>
    <td width="50%" valign="top">
      <h3><a href="games/gta5/README.md">Lua scripting for GTA5</a></h3>
      <p>The GTA5 guide: the <code>gta</code> library for natives, script globals, players, stats, tunables and transactions.</p>
      <p><sub><a href="games/gta5/README.md">gta5/README.md</a></sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3><a href="api/README.md">Pyrodisc API</a></h3>
      <p>Read Trove leaderboards, players, delves and market prices from your own program with a personal API key. This is an HTTP API and is separate from the Lua API.</p>
      <p><sub><a href="api/">api/</a></sub></p>
    </td>
    <td width="50%" valign="top">
      <h3><a href="nexus/README.md">Nexus</a></h3>
      <p>The Pyrodisc desktop launcher for Windows.</p>
      <p><sub><a href="nexus/">nexus/</a></sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3><a href="platform/README.md">Account and Market</a></h3>
      <p>Your account, the market, the forum and support tickets on pyrodisc.one.</p>
      <p><sub><a href="platform/">platform/</a></sub></p>
    </td>
    <td width="50%" valign="top">
    </td>
  </tr>
</table>

## Write your first script

1. Save the script below as `hello.lua` in your game's scripts folder:

    | Game | Scripts folder |
    |---|---|
    | Trove | `Documents\Trove\.pyrodisc\scripts\` |
    | CS2 | `Documents\CS2\.pyrodisc\scripts\` |
    | Warframe | `Documents\Warframe\.pyrodisc\scripts\` |
    | GTA5 | `Documents\GTA5\.pyrodisc\scripts\` |

2. Open the **Scripts** page of the menu and press **Load** in the script's row.
3. Open the script's settings icon to see its controls, and change the script from there.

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

Each game's guide explains the additions to the shared engine API: [Trove](games/trove/README.md), [CS2](games/cs2/README.md), [Warframe](games/warframe/README.md) and [GTA5](games/gta5/README.md).

## Lua API reference

### Game bindings

| Game | Reference |
|---|---|
| Trove | [Guide and library pages](games/trove/README.md) below |
| CS2 | [Guide](games/cs2/README.md), [entity](games/cs2/entity.md), [events](games/cs2/events.md), [engine](games/cs2/engine.md), [render](games/cs2/render.md), [ui](games/cs2/ui.md), [combat](games/cs2/combat.md) |
| Warframe | [Guide](games/warframe/README.md), [engine](games/warframe/engine.md), [`game` table](games/warframe/game.md), [commands](games/warframe/commands.md) |
| GTA5 | [Guide](games/gta5/README.md), [natives](games/gta5/natives.md), [scripts and players](games/gta5/scripts.md), [stats and tunables](games/gta5/stats.md) |

### Shared engine libraries

| Page | What it has |
|---|---|
| [globals](games/trove/globals.md) | `print`, `require`, `load`, `loadstring` |
| [events](games/trove/events.md) | `events.render`, `tick`, `chat_message`, `net_recv`, ... |
| [ui](games/trove/ui.md) | `ui.create`, switches, sliders, combos, inputs, colors, buttons |
| [render](games/trove/render.md) | drawing on the screen, world to screen |
| [entity](games/trove/entity.md) | players, enemies and other entities from the network state |
| [network](games/trove/network.md) | send any NetEvent, parameter builders |
| [chat](games/trove/chat.md) | print, send, whisper, run a chat command |
| [menu](games/trove/menu.md) | read and write the settings of the menu |
| [files](games/trove/files.md) | read and write files in the script data folder |
| [common](games/trove/common.md) | time, keys, notifications |
| [vector](games/trove/vector.md) | `vector` type |
| [color](games/trove/color.md) | `color` type |
| [Script editor](games/trove/editor.md) | the in-game editor and its keys |

## Example scripts

| Game | Scripts |
|---|---|
| Trove | [hello.lua](games/trove/examples/hello.lua), [chat_logger.lua](games/trove/examples/chat_logger.lua), [player_names.lua](games/trove/examples/player_names.lua), [key_status.lua](games/trove/examples/key_status.lua), [chat_alert.lua](games/trove/examples/chat_alert.lua), [and more](games/trove/examples/README.md) |
| CS2 | [hello.lua](games/cs2/examples/hello.lua), [status_bar.lua](games/cs2/examples/status_bar.lua), [player_list.lua](games/cs2/examples/player_list.lua), [trace_demo.lua](games/cs2/examples/trace_demo.lua), [aim_stats.lua](games/cs2/examples/aim_stats.lua), [and more](games/cs2/examples/README.md) |
| Warframe | [status_panel.lua](games/warframe/examples/status_panel.lua), [entity_overlay.lua](games/warframe/examples/entity_overlay.lua), [command_box.lua](games/warframe/examples/command_box.lua), [teleport_tools.lua](games/warframe/examples/teleport_tools.lua), [and more](games/warframe/examples/README.md) |
| GTA5 | [hello.lua](games/gta5/examples/hello.lua), [player_list.lua](games/gta5/examples/player_list.lua), [chat_log.lua](games/gta5/examples/chat_log.lua), [natives_demo.lua](games/gta5/examples/natives_demo.lua), [stats_reader.lua](games/gta5/examples/stats_reader.lua) |

## Read it on the site

The same pages are on [docs.pyrodisc.one](https://docs.pyrodisc.one), with search and a menu. Use whichever you prefer.

## Help and contributing

Found a mistake or something unclear in a page? See [CONTRIBUTING.md](CONTRIBUTING.md). For questions about your account or a problem with Pyrodisc, open a ticket on the website, look through the [help center](https://help.pyrodisc.one) or ask in [Discord](https://discord.gg/MpgUcSdNH6).

## Licence

The text of these docs is licensed under [Creative Commons Attribution 4.0](LICENSE). The example scripts in each game's `examples/` folder and the code blocks in the pages are licensed under the [MIT License](LICENSE-CODE), so you can use them in your own scripts.

<br>

<div align="center">
  <sub>© 2026 Pyrodisc. Pyrodisc is not affiliated with or endorsed by the publishers of the games it supports.</sub>
</div>