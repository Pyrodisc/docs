# vector

A 3D vector with fields `x`, `y`, `z`. World space is x and z horizontal, y up. For screen positions only `x` and `y` matter.

## vector / vector.new

```lua
vector(x, y, z) -> vector
vector.new(x, y, z) -> vector
```

Missing components are 0.

## vector.is

```lua
vector.is(value) -> boolean
```

## Operators

`a + b`, `a - b`, `-a`, `a * b` (component wise), `a * number`, `number * a`, `a / b`, `a / number`, `a == b`, `tostring(a)`.

## Methods

| Method | Returns |
|---|---|
| `v:unpack()` | `x, y, z` |
| `v:length()` | length |
| `v:length2d()` | length on the x/z plane |
| `v:dist(other)` | distance |
| `v:dist2d(other)` | distance on the x/z plane |
| `v:dot(other)` | dot product |
| `v:cross(other)` | cross product |
| `v:normalized()` | unit vector (zero vector stays zero) |
| `v:lerp(other, t)` | point between `v` (t = 0) and `other` (t = 1) |
| `v:to_screen()` | screen position as a vector, `nil` when not visible (same as `render.world_to_screen`) |

## Example

```lua
local a, b = vector(0, 0, 0), vector(3, 0, 4)
print(a:dist(b), (a + b) * 0.5)
```
