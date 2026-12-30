# files

Files live in the `data` folder inside the game's scripts folder (`Documents\<Game>\.pyrodisc\scripts\data\`). Paths are relative with `/` (or `\`) separators. Absolute paths, drive letters, `..`, empty segments and names that end in a dot or space are rejected. Files are limited to 8 MB.

## files.read

```lua
files.read(path) -> string | nil
```

## files.write

```lua
files.write(path, data) -> boolean
```

Creates missing folders. The file is replaced atomically.

## files.exists

```lua
files.exists(path) -> boolean
```

## files.list

```lua
files.list(path) -> table
```

Sorted names in a folder (`""` is the data folder itself). Folders end with `/`. At most 1000 entries.

## files.remove

```lua
files.remove(path) -> boolean
```

Deletes a file.

## Example

```lua
local n = tonumber(files.read("counter.txt") or "0") + 1
files.write("counter.txt", tostring(n))
print("loaded " .. n .. " times")
```
