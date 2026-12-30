# Example scripts

Complete scripts you can copy into `Documents\Trove\.pyrodisc\scripts\` and load from the **Scripts** page of the menu.

| Script | What it shows | Libraries |
|---|---|---|
| [hello.lua](hello.lua) | A card with two controls and text drawn on the screen. | [ui](../ui.md), [events](../events.md), [render](../render.md) |
| [chat_logger.lua](chat_logger.lua) | Writing every chat line to `chat.log` in the script data folder, with a switch for whispers only. | [events](../events.md), [files](../files.md), [common](../common.md) |
| [player_names.lua](player_names.lua) | Drawing the names of nearby players, with a distance limit and a color picker. | [entity](../entity.md), [render](../render.md), [ui](../ui.md) |
| [key_status.lua](key_status.lua) | Showing WASD, Shift and Space under the crosshair while they are held. | [common](../common.md), [render](../render.md), [ui](../ui.md) |
| [net_counter.lua](net_counter.lua) | Counting incoming NetEvents and outgoing `MovementUpdate` events, with an overlay and a totals printout. | [events](../events.md), [render](../render.md), [ui](../ui.md) |
| [world_watch.lua](world_watch.lua) | Counting entity spawns, despawns and world changes. | [entity](../entity.md), [events](../events.md), [render](../render.md) |
| [chat_alert.lua](chat_alert.lua) | Notifying when a chat line contains a chosen word. | [events](../events.md), [common](../common.md), [ui](../ui.md) |

To try one, save the file in `Documents\Trove\.pyrodisc\scripts\`, open the Scripts page and press **Load** in its row. The [Lua scripting guide](../README.md) explains how scripts are loaded and run.

The examples are licensed under the [MIT License](../../../LICENSE-CODE).
