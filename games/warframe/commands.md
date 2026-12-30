# Game commands

Commands run on the Present thread. They are available from the Diagnostics page Commands card, from Lua as `chat.run("...")` or `game.run_command("...")`, and from any script via `game.commands()` and `game.command_usage(name)`. Output goes to the Lua console under `commands`, the debug log and the Commands card. The registry mirrors the trove command layout under `core\commands\`; aliases can chain up to four levels.

| Command | Usage | Effect |
|---|---|---|
| `help` | `help [command]` | List commands or show one usage |
| `commands` | `commands` | List every registered command |
| `alias` | `alias | alias <name> <command...> | alias remove <name>` | List or manage aliases |
| `status` | `status` | Runtime summary, plus one line per feature group with enabled state, inactive reason, counters and last action |
| `debug` | `debug` | Build mode, versions, open key, config, binds, scripts, patterns, cursor and feature status |
| `patterns` | `patterns [name filter]` | Pattern resolution table and inline detour state |
| `player` | `player` | Local player state, vitals, position and panel flags |
| `camera` | `camera` | Camera and controller state and FOV |
| `world` | `world` | Region manager, entity sample and replication summary |
| `mission` | `mission [end|fail|respawn|abort|continue|consumable|revive]` | Mission read model summary or a mission helper action |
| `entities` | `entities [player|npc|pickup|object|name filter]` | Entity sample rows |
| `network` | `network [export]` | Capture, dispatch, catalog and send filter counters; optional catalog export |
| `catalog` | `catalog [list|export]` | Embedded catalog counts, runtime entries or JSON export |
| `settings` | `settings [filter]` | List settings ids and values |
| `get` | `get <setting>` | Read one bindable setting |
| `set` | `set <setting> <value>` | Write one bindable setting |
| `toggle` | `toggle <setting>` | Flip a switch or advance a choice |
| `binds` | `binds [list|clear]` | List or clear hotkey binds |
| `config` | `config [list|load|save|delete] [name]` | Read or manage engine config files |
| `esp` | `esp [on|off]` | Toggle the ESP overlay setting |
| `fov` | `fov [on|off|<degrees 20-120>]` | Toggle or set the FOV override setting |
| `aimlock` | `aimlock <entity id|clear>` | Lock or clear the aimbot target |
| `cast` | `cast <1-4>` | Activate an ability slot |
| `fire`, `reload` | `fire`, `reload` | Send one left click or reload key |
| `teleport` | `teleport <x> <y> <z> | teleport save | teleport recall` | Local avatar teleport and save/recall |
| `pickup` | `pickup [interact|auto on|off|collect <id>]` | Pickup interaction, auto pickup toggle or pickup object collection |
| `revive` | `revive` | Call the avatar instant revive handler |
| `credits` | `credits [amount]` | Call the GiveCreditsRMI handler |
| `xp` | `xp [amount]` | Call the avatar XPEventRMI handler |
| `item` | `item` | Call the player item command virtual |
| `chat` | `chat <message...>` | Send a chat line into the game chat input |
| `whisper` | `whisper <target> <message...>` | Send a whisper line |
| `send` | `send <hex>` | Raw datagram to the last outbound destination |
| `packettool` | `packettool [kind]` | Run packet tool kind 0 to 3 |
| `filter` | `filter` | Send filter bridge counters and hold rules |
| `anchors` | `anchors` | Resolved game object anchors |

Commands change menu settings, binds, configs and trigger the mapped feature actions, Lua bindings and network send paths. Rewrites still fail closed without a socket salt.
