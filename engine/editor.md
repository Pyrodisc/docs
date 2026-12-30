# Script editor

An in-game editor for the files in the scripts folder (`Documents\<Game>\.pyrodisc\scripts\`). Open it from the Scripts page: the pencil icon in a script's row opens that script in a tab, the file button in the toolbar opens the panel itself and the plus button creates a new script.

## Panel

- **Open script...** lists every `.lua` file in the scripts folder; each opens in its own tab (a dot marks unsaved changes, middle click or the x closes a tab, closing an unsaved tab asks first).
- **+** creates a new script from a small template (the `.lua` ending is added when missing; an existing name is refused).
- **Save** writes the file. **Save and reload** (play icon) saves, checks the syntax and reloads the script; a syntax error is saved but the running script is left alone.
- **Find** opens a bar with a live match count, Prev and Next (Enter, Shift+Enter).
- The status bar shows the syntax check of the buffer (run half a second after you stop typing, in a throw-away Lua state, nothing is executed), the line and column, the line count and whether the file is modified. A syntax error also marks its line in the gutter and in the text; click the message to jump to it. An error the running script throws (the `file.lua:12: message` line in the console) is marked the same way and shown as `Runtime error, line 12: ...` until the next load of the script; a syntax error takes precedence in the status bar.
- The window can be resized from its right edge, bottom edge or bottom right corner. Ctrl+wheel over the text changes the font size (8 to 22, default 11).

## Keys

The editor takes the keyboard whenever its window is the foreground window and no other input (find, new name) is active, with the caret blinking, also after you drag the window. The menu hotkeys and the menu search do not fire while you type.

| Key | Action |
| --- | --- |
| Ctrl+S | save |
| Ctrl+Enter | save and reload |
| Ctrl+F | find |
| Ctrl+Z, Ctrl+Y, Ctrl+Shift+Z | undo, redo |
| Ctrl+A, Ctrl+C, Ctrl+X, Ctrl+V | select all, copy, cut, paste (copy and cut without a selection take the whole line) |
| Ctrl+K | toggle `--` comment on the selected lines (Ctrl+/ too on layouts that have it) |
| Ctrl+Shift+K | delete the selected lines |
| Ctrl+D | duplicate the selected lines |
| Alt+Up, Alt+Down | move the selected lines |
| Tab, Shift+Tab | indent, unindent (the selected lines, or one step at the cursor) |
| Ctrl+Left / Right / Backspace / Delete | by word |
| Home, End, Ctrl+Home, Ctrl+End, PgUp, PgDn | navigation; add Shift to select |
| drag in the text | select, with auto-scroll past the edges; Shift+click extends |
| double click, triple click | select a word, a line |
| click, drag, Shift+click on a line number | select a line, several lines, extend by lines |

Enter keeps the indent and adds a step after `function`, `if`, `do`, `repeat`, `{`, `(` and `else`; typing `end`, `else`, `until`, `}` or `)` as the first word of a line takes the step back. The indent unit is what the file already uses (tab or four spaces, a tab for a new file).

## Notes

- Highlighting is a line tokenizer with carry-over state for long strings and block comments. Keywords, `nil` / `true` / `false`, numbers, strings, comments, function calls, the standard library and the script API (`ui`, `events`, `render`, ...) get their own colors.
- Files are limited to 4 MB. Names cannot contain a path.
- Undo keeps up to 100 snapshots and 24 MB per tab.
