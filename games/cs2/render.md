# CS2 rendering

Rendering resources, draw helpers, projection helpers, and script ESP layers and indicators.

## Rendering resources and draw helpers

`render` keeps the original primitives and adds loaded resources, fonts, shaders, blur and 2D
transforms. Resources are owned by the script that created them (per-script and global limits below),
load asynchronously and are cleaned up on script unload, reload, map change, device reset and shutdown.
Everything in this section needs `cs2.extend()`.

- `render.LoadImage(path, opts?)` decodes PNG, JPEG, BMP or GIF from `scripts/data` with WIC.
- `render.LoadImageRGBA(width, height, pixels, opts?)` uploads a raw RGBA byte string or table.
- `render.LoadSVG(source_or_path, width?, height?, opts?)` rasterizes SVG with nanosvg.
- `render.LoadGIF(path, opts?)` decodes all frames (up to 256) with per-frame delays. GIF frames are composed
  (offset, disposal, transparency), so optimized GIFs play. An icon file with several sizes fails with an
  error, in `LoadImage` too.
- `render.LoadGameTexture(path, opts?)` decodes a VPK VTEX texture under `panorama/` or `materials/`.
- `render.LoadAvatar(player, opts?)` returns a failed handle; no verified local avatar source exists.
- Options: `max_size` (default 4096, clamped 1..4096). Images decode on the next tick; `opts.async`
  is accepted, all loaders are asynchronous.
- Handles: `loaded()`, `failed()`, `error()`, `size()`, `width()`, `height()`, `frames()`, `release()`.
  `render.DrawImage(img, min, max, color?, opts?)` takes `uv0`, `uv1`, `rounding`, `rotation`, `pivot`
  and `frame` (0 is the first); without `frame` animated GIFs advance automatically. `render.image_quad(image, p1, p2, p3, p4, color?, uv0?, uv1?)`
  draws a quad, `render.world_plane(image, origin, right, down, color?, opts?)` projects four world
  corners and `render.world_text(size, world_pos, color, flags, text, opts?)` draws billboard text.
- `render.LoadFont(source, opts?)` accepts `bundled:quicksand`, `system:<family>` (restricted to
  the Windows Fonts folder), or `file:<path>` in `scripts/data`. Options: `size`, `outline` (0..4), `shadow`,
  `shadow_offset`, `oversample_h`/`oversample_v` (1..4), `hinting` (`auto` maps to pixel snap, `none`
  disables it), `pixel_snap`, `msdf` (returns nil; no MSDF atlas generation). Methods: `valid()`,
  `name()`, `release()`.
- `render.text_ex(size, pos, color, flags, text, opts?)` supports `font`, `outline`, `outline_color`,
  `shadow`, `shadow_offset`, `shadow_color`, `wrap`, `rotation`, `pivot`; alignment flags `l/c/r`,
  `t/v/b` and legacy `o` apply. `render.text_measure(font, size, text, opts?)` returns
  `{ width, height, lines }`.
- Shapes: `render.rect_gradient(min, max, tl, tr, br, bl, rounding?)`,
  `render.line_gradient(a, b, ca, cb, thickness?)`, `render.rect_shadow(min, max, color, rounding?, spread?)`,
  `render.glow(center, radius, color, intensity?)`, `render.glow_rect(min, max, color, rounding?, blur?)`,
  `render.capsule(a, b, radius, color, thickness?, filled?)`, `render.capsule_filled(...)`,
  `render.arc(center, radius, start_deg, end_deg, color, thickness?)`. Gradient rectangles use axis
  aligned corners.
- Transforms and clip: `render.push_clip(min, max)`, `render.pop_clip()`,
  `render.push_transform({ translate = vector, rotate = degrees, scale = number_or_vector, pivot = vector })`,
  `render.pop_transform()`. Depth limits are 16 clips and 8 transforms; unclosed clips are unwound
  when another script draws and unclosed transforms at the next frame. New draw helpers, text and images honor the transform stack.
- `render.backdrop(min, max, { blur = 0..16, rounding = 0, tint = color, opacity = 1 })` and
  `render.blur(min, max, radius, opts?)` blur the game frame behind the overlay with a single-pass
  screen-space shader. Limit: 8 per script and 32 per frame; one backbuffer copy per frame when used.
- `render.CreateShader(source, callback?)` compiles an HLSL `ps_4_0` pixel shader with `main`. Contract:
  `cbuffer UserParams : register(b0) { float4 params[8]; }`,
  `cbuffer ShaderGlobals : register(b1) { float4 rect; float4 screen; float4 timing; }`,
  `Texture2D texture0 : register(t0)`, `Texture2D backdrop : register(t1)` and
  `SamplerState sampler0 : register(s0)` with input `pos`, `col`, `uv`. `callback(shader, ok, error)`
  runs on the render tick after compile. Methods: `loaded()`, `failed()`, `error()`, `release()`.
  `render.DrawShader(shader, min, max, opts?)` takes `params` (up to 32 floats), `image`, `backdrop`,
  `uv0`, `uv1`, `color`, `blend` (`alpha`, `additive`, `premultiplied`) and `rounding` (reserved).
  Limits: 16 shaders per script, 64 global, 32 KB source; 16 shader draws per script per frame, 512
  total per frame. D3D11 only (CS2 is fixed to D3D11).
- Limits: 64 images per script and 256 global; 4096 px max dimension; 32 MB decoded per image,
  64 MB per script and 256 MB global. Fonts: 8 per script and 32 global. Violations return clear Lua
  errors and leave existing resources intact.

## Projection helpers

`projection` exposes view-space helpers in logical screen pixels matching `render.world_to_screen`:

- `projection.view_matrix()` returns the 16 row-vector view matrix values or nil.
- `projection.world_to_screen(vec)` returns a vector or nil.
- `projection.bounds(min, max)` returns `{ left, top, right, bottom, valid }` for a world AABB.
- `projection.rect(center, half_extents, yaw_deg?)` returns the screen bounds of a yaw-rotated box.
- `projection.sphere(center, radius)` returns `{ x, y, rx, ry, valid }`.
- `projection.capsule(a, b, radius)` returns `{ x1, y1, x2, y2, radius, valid }`.
- `projection.hitbox(entity_or_id, index)` returns `{ shape, bounds, ellipse, capsule, valid }` using the
  player snapshot hitboxes (`shape` 0 box, 1 sphere, 2 capsule).

## Script ESP layers and indicator stack

- `esp.AddText(label, callback, opts?)`, `esp.AddBar(label, callback, opts?)` and
  `esp.AddItem(label, callback, opts?)` register dynamic layers in the ESP layout system. They
  appear as palette layers in the ESP editor, in the enemy/team/self layouts and in the preview.
  Options: `id` (stable element id), `targets` (`"enemies"`, `"team"`, `"self"`, `"all"` or mask),
  `enabled` (default true). New enabled layers are auto-placed into their target layouts and follow
  the layout slot, style, scale, alpha and menu-open behavior. Handles support `set_callback(fn)`,
  `set_visible(bool)` and `remove()`.
- Callbacks receive `(entity, ctx)` where `entity` matches the `cs2.entity` table shape (the preview
  supplies a sample entity) and `ctx` has `left/top/right/bottom/width/height/x/y`, `visibility`,
  `alpha`, `scale`, `target` and `preview`. `visibility` is true for teammates, which are not traced.
  - Text callback returns `text[, color]` or `{ text = ..., color = ... }`.
  - Bar callback returns `fraction[, text[, color]]` or `{ fraction = ..., text = ..., color = ... }`.
  - Item callback returns `image_or_text[, color]` or `{ image = image, text = ..., color = ..., size = ... }`.
- `indicators.Text(label, text, color?)`, `indicators.Lines(label, lines, color?)`,
  `indicators.Spinner(label, color?)` and `indicators.Icon(label, image, color?)` add script entries to
  the same stack as the Active features list (position and color come from
  Panorama > HUD). Handles expose `visible`, `text`, `label`, `order`,
  `color` properties and `set_visible`, `set_text`, `set_label`, `set_color`, `set_order`, `set_image`,
  `set_spinner_speed`, `remove`. Capacity is 64 items; entries are removed on script unload.
