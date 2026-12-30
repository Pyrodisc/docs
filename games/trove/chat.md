# chat

## chat.print

```lua
chat.print(text, color)
```

| Parameter | Type | Description |
|---|---|---|
| `text` | string | Line shown in the game's info chat tab. Only you see it. |
| `color` | color, optional | Text color. Default is the game's info color. |

## chat.send

```lua
chat.send(text, channel) -> boolean
```

Sends a chat line to a channel (`"trade"`, `"delve"`, ...; empty is the default channel). Returns `true` when queued.

## chat.whisper

```lua
chat.whisper(player, text) -> boolean
```

Sends a whisper to a player name.

## chat.run

```lua
chat.run(command_line) -> boolean
```

Runs a Pyrodisc chat command as if it was typed in the game chat, for example `chat.run("fly")`. Returns `false` when the command does not exist.

## Example

```lua
events.chat_message:set(function(m)
	if m.whisper and m.text == "!ping" then
		chat.whisper(m.sender, "pong")
	end
end)
```
