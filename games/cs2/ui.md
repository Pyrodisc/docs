# CS2 menu and UI scripting

Script UI controls, Panorama, HUD windows, configs, keybinds, banners, screenshots, commands and engine pages.

## Menu and UI scripting

The engine's own API: `ui.create(title, icon?)` creates a group on the Scripts page with the controls
`switch`, `slider`, `combo`, `input`, `color_picker`, `button` and `label`. Elements have `get()`,
`set()`, `set_callback(fn)`, `tooltip`, `label`, `visible` and `disabled`.

`ui.tab(name, icon?)` gives the script an entry of its own in the sidebar, under "Script tabs", that shows the same
groups. Call it while the script loads. The name is shown as written and cut to the sidebar's width, `""` takes the
entry away, and an unknown icon name gives the script icon. The entry goes when the script unloads or fails; a tab
that was open comes back with a reload.

## `panorama`

The global `panorama` table (also exposed as `cs2.panorama`) queues JavaScript and panel operations to the game main thread. Operations are asynchronous: calls return whether the work was queued, and the script or panel change runs on a later main-loop frame. A missing target panel or a JavaScript exception is handled on the main thread and does not throw into Lua. Up to 64 scripts of 64 KiB each can be pending.

- `panorama.available()` reports whether the Panorama UI engine slot and the main-thread bridge are ready.
- `panorama.execute(script, target?)` queues a JavaScript string. With `target` omitted or empty it runs in the global V8 context; with a panel id or `panorama.find` handle it runs in that panel's context so `$.GetContextPanel()` and `$("#child")` work. Panel scripts resolve the target by matching the context panel id first, then `$("#id")`, then the context panel. `panorama.run_script` is an alias.
- `panorama.loadstring(script, target?)` returns a callable that queues the script when called, or `nil, reason` for an empty script or invalid target. Example: `panorama.loadstring([[GameStateAPI.SubmitPlayerReport(...)]], "CSGOMainMenu")()`.
- `panorama.find(id)` returns a panel handle with `:id()`, `:set_visible(on)`, `:set_text(text)`, `:set_style(props_or_name, value?)`, `:add_class(name)`, `:remove_class(name)`, `:set_class(name, on)`, `:execute(script)`, `:dispatch_event(name, ...)` and `:create(kind, id, props?)`. The handle stores the panel id and resolves the live panel on every queued operation, so it follows panel recreation.
- Top-level `set_visible(target, on)`, `set_text(target, text)`, `set_style(target, props_or_name, value?)`, `add_class`, `remove_class` and `set_class` accept a panel id or handle and queue the same operations. Visibility uses the native panel visibility setter with the original visibility saved on first use.
- `set_style` accepts a table such as `{ opacity = 0.5, backgroundColor = "rgba(0,0,0,0.8)" }` or a property name and value. Values are assigned through `panel.style[...]`.
- `panorama.native_visible(id_or_handle, on)` sets native panel visibility directly with original-state save, `panorama.restore(id_or_handle)` restores the visibility, clears every style property touched on that panel (opacity returns to 1, other properties to the stylesheet default), restores class flags, clears changed text, deletes panels created under it and drops the saved state. Tracking resets on map change. A script that unloads gets the same restore for what it changed (not for `execute` or `dispatch_event`). What a JavaScript string or an event changed stays, the mod cannot tell what it was: undo it yourself in `events.shutdown`. That works when the script is unloaded, not when the whole menu is unloaded (END), where the queue no longer runs.
- `panorama.notify(text, seconds?, rgb?)` creates a script Label toast under the native `Hud` panel at the top center; it removes itself after the timeout. `panorama.popup(title, body, seconds?, rgb?)` creates a centered script popup card with the same lifetime. Both use the verified `$.CreatePanel` and `$.Schedule` paths and are removed with panel recreation on map change.
- `panorama.dump(tag)` queues a main-thread panel map dump of the live Panorama panels and visibility flags into the game log for diagnostics.
- `panorama.dispatch_event(name, ...)` queues `$.DispatchEvent(name, ...)` in the global context; a panel handle's `:dispatch_event` queues it in that panel's context.
- `panorama.create(kind, parent, id, props?)` queues `$.CreatePanel(kind, parentPanel, id, props)` in the parent panel's context. Property values may be strings, numbers, booleans or nested tables; Lua function callbacks are not bridged yet. Children created through the API are deleted by `panorama.restore(parent)`.

Custom local texture files are not verified; shipped textures remain available through `url("file://{images}/...")` in `backgroundImage`.

Example:

```lua
if panorama.available() then
	local hud = panorama.find("CSGOHud")
	hud:set_visible(false)
	panorama.set_style("CSGOHudReticle", { opacity = 0.5 })
	panorama.execute("GameInterfaceAPI.ConsoleCommand('jointeam 0 1')", "CSGOMainMenu")
end
```

## `game` colour helpers

- `game.menu_color(setting_id, rgb)` sets the colour of a colour-paired setting (for example
  `game.menu_color("vis_chams_enemies", 9408511)`); `game.menu_color_get(setting_id)` returns the
  stored RGB integer or nil when the setting has no colour.
- `game.menu_get(setting_id)`, `game.menu_set(setting_id, value)` and `game.menu_ids()` read and write
  the engine settings table from Lua.
- A chams `*_material` setting is 0 to 7: Flat, Lit, Metal, Glass, Ghost, Glow edge, Textured, Pulse. The numbers of
  removed looks are still taken: 8 and 9 (Flicker, Strobe) become 7, 10 to 16 become 0. `menu_get` gives the new
  number from the next frame on.

## `cs2.screenshot`

- `Capture()` requests a back buffer capture of the next presented frame; the BMP is written under
  `.pyrodisc\saved\screenshots`.
- `Status()` returns `pending`, `ok`, `count`, `width`, `height`, `path` and `message` for the last
  capture request.

## `cs2.banner`

- `Show(kind, text)` queues a top-centre banner for `hud_banner_duration` ms. `kind` is `info`,
  `success`, `warning`/`warn`, `error` or `debug`; unknown kinds fall back to `info`.
- `Count()` returns the number of banners currently in the queue (expired entries are removed on the
  next UI frame).

## `cs2.commands`

- `Execute(line)` runs a game command and returns `ok, output`. `ok` is false for an unknown command.
- `Help()` returns the command help text.
- `Known(name)` reports whether the name is a game command.

Commands: `help`, `status`, `patterns`, `entities [filter]`, `players`, `config
list|active|save <n>|load <n>|delete <n>|export <n>`, `keybinds
list`, `hud list|on <w>|off <w>|reset [w]|opacity <w> <value>`, `lineup
list|save <name>|select <n>|go|remove <n>`, `netinfo`, `hitrate` (hit rate per gun on this map, also printed to the game console), `banner <text>`, `menu` and `lua <code>`.

## `cs2.config`

Thin wrappers over the engine config store (`Documents\CS2\.pyrodisc\configs`); the Config page uses
the same functions.

- `List()` returns config names, `Active()` and `Last()` the active and last loaded names.
- `Save(name)`, `Load(name)`, `Delete(name)` and `Refresh()` return/succeed like the Config page
  actions (`Delete` moves the config to Recently deleted).
- `Export(name)` returns the config text or nil; `Import(text)` creates a config from text and returns
  its name or nil.

## `cs2.hud`

- `Windows()` returns the HUD window tables (`watermark`, `hotkeys`, `players`, `bomb`, `grenades`,
  `events`, `drops`, `spectators`, `economy`, `status`, `debug`).
- `Get(name)` returns one window table with `id`, `open`, `opacity`, `title`, `max_rows`, `x`
  and `y`, or nil.
- `SetOpen(name, on)` shows or hides a window.
- `Set(name, key, value)` updates `opacity` (10..100), `max_rows` (1..30, the rows the window is high unless Dynamic rows is on), `title` or `open`; returns false for an unknown window or key.
- `Reset(name?)` resets one window or all windows and their settings.

Every HUD window is draggable while the menu is open. The state serializes to the config as
`hud.<name>.*` keys.

## `cs2.keybinds`

- `List()` returns bound settings with `id`, `label`, `key`, `key_code`, `mode` (`toggle`, `hold`,
  `set`) and `value`.

## Console and engine pages

- The engine Lua console on the Scripts page runs Lua and its own commands only.
- The HUD windows card in Settings controls the banner settings and every overlay window (show/hide,
  opacity, rows, title, reset).
- Config saves, loads, exports and imports menu settings, hotkeys and HUD window state through the engine Config page or `cs2.config`.
