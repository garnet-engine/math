# garnet-math

Various vector and matrix math constructs

## Installation

1. Add the dependency to your `shard.yml`:

   ```yaml
   dependencies:
     garnet-math:
       github: garnet-engine/garnet-math
   ```

2. Run `shards install`

## Usage

```crystal
require "garnet-math"
```

### Vectors

`Vec2` and `Vec3` are the engine's only vector types: `Float32` value
structs with `x`/`y`/`z`. Constructors and scalar operators accept any
`Number`, so no `_f32` suffixes are needed.

```crystal
include Garnet::Math

velocity = Vec2.new(3, 4)
velocity.length                # => 5.0
velocity.normalized * 2        # unit vector scaled by 2
velocity.lerp(Vec2.zero, 0.25) # unclamped linear interpolation
x, y = velocity                # vectors are Indexable, so they destructure
up = Vec3.up                   # also Vec3.forward (-Z), Vec3.right, zero, one
```

Both offer `+ - * /` (scalar or component-wise), unary `-`, `dot`, `cross`
(a scalar for `Vec2`), `length`, `length_squared`, `distance`,
`normalized`, `lerp`, `abs`, `min`, `max`, `zero?`, `finite?`, `copy_with`
and `to_tuple`. `normalized` returns the vector unchanged when its length is
zero; `normalized?` returns `nil` instead. `Vec2` adds `angle`, `rotate`,
`perpendicular`, `from_angle` and `to_vec3`; `Vec3` adds `xy`.

The older names are deprecated aliases of the same types: `Vector2D` and
`Point` are `Vec2`, `Vector3D` is `Vec3` (its `dx`/`dy`/`dz` accessors are
deprecated in favour of `x`/`y`/`z`). `Garnet::Physics::Vec2` and
`Garnet::Physics3D::Vector` are the same types too.

### Matrices and rectangles

`Mat4` transform builders (`translate`, `scale`, `rotate_x/y/z`) accept any
`Number` or a `Vec2`/`Vec3`. `Mat4.translation(vector)` builds a translation;
`#transform_point(Vec2 | Vec3)` and `#transform_direction(Vec3)` apply one.
`#translation` (a `Vec3`), `#translation_xy` (a `Vec2`), `#translation_2d`,
`#rotation_2d` and `#scale_2d` read placements back. `Mat4.look_at(eye,
target, up)` is a view matrix; `Mat4.facing(eye, target, up)` is its
inverse, an object matrix whose -Z faces the target. `Mat4.look_at_2d(position,
target)` is the 2D counterpart: its +X axis points at *target*.

`Rect.new` accepts any `Number`; `#origin` and `#center` return `Vec2`.

`Quaternion.euler(yaw:, pitch:, roll:)`, `.from_matrix(m)` (ignores scale),
`.look_rotation(forward, up)` (-Z along *forward*), `#*` (composition, right
operand first), `#rotate(vector)` and `#conjugate` complement `axis_angle`
and `slerp`.

3D is right-handed and Y-up; cameras look down -Z.

## Contributing

1. Fork it (<https://github.com/garnet-engine/garnet-math/fork>)
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new Pull Request

## Contributors

- [Stephen Belanger](https://github.com/qard) - creator and maintainer

## Large-world double-precision coordinates

`Vec3d`, `Bounds3d`, `Mat4d`, `WorldPosition`, and `FloatingOrigin` store world
coordinates in `Float64` and rebase local `Float32` render/physics frames around
the camera whenever it drifts past `FloatingOrigin#threshold`, preserving
sub-millimeter precision at planetary scales.
