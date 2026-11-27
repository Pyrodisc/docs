<div align="center">

<a href="https://docs.pyrodisc.one">
  <img src="assets/logo.png" alt="Pyrodisc" width="120" height="120">
</a>

# Pyrodisc Docs

**The Lua scripting API for Trove, example scripts and the Pyrodisc API guides**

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
      <h3><a href="trove/README.md">Lua scripting for Trove</a></h3>
      <p>The guide to start with: where scripts go, how they are loaded and run, the sandbox, the script editor and the Lua console.</p>
      <p><sub><a href="trove/README.md">trove/README.md</a></sub></p>
    </td>
    <td width="50%" valign="top">
      <h3><a href="trove/README.md#libraries">Lua API reference</a></h3>
      <p>One page per library: every function with its parameters, what it returns and a short example.</p>
      <p><sub><a href="trove/">trove/</a></sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3><a href="trove/examples/README.md">Example scripts</a></h3>
      <p>Complete scripts you can copy into your scripts folder, load and change.</p>
      <p><sub><a href="trove/examples/">trove/examples/</a></sub></p>
    </td>
    <td width="50%" valign="top">
      <h3><a href="api/README.md">Pyrodisc API</a></h3>
      <p>Read Trove leaderboards, players, delves and market prices from your own program with a personal API key. This is an HTTP API and is separate from the Lua API.</p>
      <p><sub><a href="api/">api/</a></sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3><a href="nexus/README.md">Nexus</a></h3>
      <p>The Pyrodisc desktop launcher for Windows.</p>
      <p><sub><a href="nexus/">nexus/</a></sub></p>
    </td>
    <td width="50%" valign="top">
      <h3><a href="platform/README.md">Account and Market</a></h3>
      <p>Your account, the market, the forum and support tickets on pyrodisc.one.</p>
      <p><sub><a href="platform/">platform/</a></sub></p>
    </td>
  </tr>
</table>

## Write your first script

1. Save the script below as `hello.lua` in `.pyrodisc/scripts/`, next to the game exe.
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

The [Lua scripting guide](trove/README.md) explains each step, and what scripts can and cannot do.

## Lua API reference

| Page | What it has |
|---|---|
| [globals](trove/globals.md) | `print`, `require`, `load`, `loadstring` |
| [events](trove/events.md) | `events.render`, `tick`, `chat_message`, `net_recv`, ... |
| [ui](trove/ui.md) | `ui.create`, switches, sliders, combos, inputs, colors, buttons |
| [render](trove/render.md) | drawing on the screen, world to screen |
| [entity](trove/entity.md) | players, enemies and other entities from the network state |
| [network](trove/network.md) | send any NetEvent, parameter builders |
| [chat](trove/chat.md) | print, send, whisper, run a chat command |
| [menu](trove/menu.md) | read and write the settings of the menu |
| [files](trove/files.md) | read and write files in the script data folder |
| [common](trove/common.md) | time, keys, notifications |
| [vector](trove/vector.md) | `vector` type |
| [color](trove/color.md) | `color` type |
| [Script editor](trove/editor.md) | the in-game editor and its keys |

## Example scripts

| Script | What it shows |
|---|---|
| [hello.lua](trove/examples/hello.lua) | A card with two controls and text drawn on the screen. |
| [chat_logger.lua](trove/examples/chat_logger.lua) | Writing every chat line to a file with `files`. |
| [player_names.lua](trove/examples/player_names.lua) | Drawing the names of nearby players with `entity` and `render`. |

## Read it on the site

The same pages are on [docs.pyrodisc.one](https://docs.pyrodisc.one), with search and a menu. Use whichever you prefer.

## Help and contributing

Found a mistake or something unclear in a page? See [CONTRIBUTING.md](CONTRIBUTING.md). For questions about your account or a problem with Pyrodisc, open a ticket on the website, look through the [help center](https://help.pyrodisc.one) or ask in [Discord](https://discord.gg/MpgUcSdNH6).

## Licence

The text of these docs is licensed under [Creative Commons Attribution 4.0](LICENSE). The example scripts in `trove/examples/` and the code blocks in the pages are licensed under the [MIT License](LICENSE-CODE), so you can use them in your own scripts.

<br>

<div align="center">
  <sub>© 2026 Pyrodisc. Pyrodisc is not affiliated with or endorsed by the publishers of the games it supports.</sub>
</div>
