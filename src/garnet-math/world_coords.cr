require "./vec"

module Garnet::Math
  # Double-precision 3D vector (`Float64`) for large-world coordinates and origin rebasing.
  struct Vec3d
    getter x : Float64
    getter y : Float64
    getter z : Float64

    def initialize(@x : Float64 = 0.0, @y : Float64 = 0.0, @z : Float64 = 0.0)
    end

    def self.zero : self
      new(0.0, 0.0, 0.0)
    end

    def self.from_vec3(vec : Vec3) : self
      new(vec.x.to_f64, vec.y.to_f64, vec.z.to_f64)
    end

    def to_vec3 : Vec3
      Vec3.new(@x.to_f32, @y.to_f32, @z.to_f32)
    end

    def +(other : Vec3d) : Vec3d
      Vec3d.new(@x + other.x, @y + other.y, @z + other.z)
    end

    def -(other : Vec3d) : Vec3d
      Vec3d.new(@x - other.x, @y - other.y, @z - other.z)
    end

    def *(other : Float64) : Vec3d
      Vec3d.new(@x * other, @y * other, @z * other)
    end

    def - : Vec3d
      Vec3d.new(-@x, -@y, -@z)
    end

    def dot(other : Vec3d) : Float64
      @x * other.x + @y * other.y + @z * other.z
    end

    def cross(other : Vec3d) : Vec3d
      Vec3d.new(
        @y * other.z - @z * other.y,
        @z * other.x - @x * other.z,
        @x * other.y - @y * other.x
      )
    end

    def length_squared : Float64
      @x * @x + @y * @y + @z * @z
    end

    def length : Float64
      ::Math.sqrt(length_squared)
    end

    def distance(other : Vec3d) : Float64
      (self - other).length
    end

    def normalized : Vec3d
      len = length
      len > 1e-12 ? self * (1.0 / len) : Vec3d.zero
    end

    def lerp(other : Vec3d, weight : Float64) : Vec3d
      self + (other - self) * weight
    end

    def finite? : Bool
      @x.finite? && @y.finite? && @z.finite?
    end
  end

  # Double-precision axis-aligned 3D bounding box for large worlds.
  struct Bounds3d
    getter minimum : Vec3d
    getter maximum : Vec3d

    def initialize(@minimum : Vec3d, @maximum : Vec3d)
      unless @minimum.finite? && @maximum.finite? &&
             @minimum.x <= @maximum.x && @minimum.y <= @maximum.y && @minimum.z <= @maximum.z
        raise ArgumentError.new("Expected ordered finite double-precision 3D bounds")
      end
    end

    def center : Vec3d
      @minimum * 0.5 + @maximum * 0.5
    end

    def extents : Vec3d
      @maximum - @minimum
    end

    def contains?(point : Vec3d) : Bool
      @minimum.x <= point.x <= @maximum.x &&
        @minimum.y <= point.y <= @maximum.y &&
        @minimum.z <= point.z <= @maximum.z
    end

    def intersects?(other : Bounds3d) : Bool
      @minimum.x <= other.maximum.x && @maximum.x >= other.minimum.x &&
        @minimum.y <= other.maximum.y && @maximum.y >= other.minimum.y &&
        @minimum.z <= other.maximum.z && @maximum.z >= other.minimum.z
    end
  end

  # Double-precision 4x4 column-major affine matrix for large-world coordinate transforms.
  struct Mat4d
    getter values : StaticArray(Float64, 16)

    def initialize(@values : StaticArray(Float64, 16))
    end

    def self.identity : self
      new(StaticArray[
        1.0, 0.0, 0.0, 0.0,
        0.0, 1.0, 0.0, 0.0,
        0.0, 0.0, 1.0, 0.0,
        0.0, 0.0, 0.0, 1.0,
      ])
    end

    def self.translation(offset : Vec3d) : self
      new(StaticArray[
        1.0, 0.0, 0.0, 0.0,
        0.0, 1.0, 0.0, 0.0,
        0.0, 0.0, 1.0, 0.0,
        offset.x, offset.y, offset.z, 1.0,
      ])
    end

    def self.scaling(scale : Vec3d) : self
      new(StaticArray[
        scale.x, 0.0, 0.0, 0.0,
        0.0, scale.y, 0.0, 0.0,
        0.0, 0.0, scale.z, 0.0,
        0.0, 0.0, 0.0, 1.0,
      ])
    end

    def transform_point(point : Vec3d) : Vec3d
      v = @values
      Vec3d.new(
        v[0] * point.x + v[4] * point.y + v[8] * point.z + v[12],
        v[1] * point.x + v[5] * point.y + v[9] * point.z + v[13],
        v[2] * point.x + v[6] * point.y + v[10] * point.z + v[14]
      )
    end

    def *(other : Mat4d) : Mat4d
      a = @values
      b = other.values
      result = StaticArray(Float64, 16).new(0.0)
      4.times do |col|
        4.times do |row|
          sum = 0.0
          4.times do |term|
            sum += a[term * 4 + row] * b[col * 4 + term]
          end
          result[col * 4 + row] = sum
        end
      end
      Mat4d.new(result)
    end

    # Converts this matrix into a `Float32` `Mat4` relative to floating *origin*.
    def relative_to(origin : Vec3d) : Mat4
      v = @values
      Mat4.new(StaticArray[
        v[0].to_f32, v[1].to_f32, v[2].to_f32, v[3].to_f32,
        v[4].to_f32, v[5].to_f32, v[6].to_f32, v[7].to_f32,
        v[8].to_f32, v[9].to_f32, v[10].to_f32, v[11].to_f32,
        (v[12] - origin.x).to_f32, (v[13] - origin.y).to_f32, (v[14] - origin.z).to_f32, v[15].to_f32,
      ])
    end
  end

  # Double-precision world-space coordinate with lossless local `Float32` conversion
  # relative to a camera-centered floating origin.
  struct WorldPosition
    getter value : Vec3d

    def initialize(@value : Vec3d = Vec3d.zero)
      raise ArgumentError.new("WorldPosition must be finite") unless @value.finite?
    end

    def initialize(x : Float64, y : Float64, z : Float64)
      initialize(Vec3d.new(x, y, z))
    end

    def relative_to(origin : Vec3d) : Vec3
      (@value - origin).to_vec3
    end

    def self.from_local(origin : Vec3d, local : Vec3) : self
      new(origin + Vec3d.from_vec3(local))
    end

    def translated(delta : Vec3d) : self
      self.class.new(@value + delta)
    end
  end

  # Tracks the active floating origin in double precision and rebases the `Float32`
  # rendering/physics frame whenever the focal point drifts past `#threshold`.
  class FloatingOrigin
    getter origin : Vec3d
    getter threshold : Float64
    getter shift_count : UInt64 = 0_u64

    def initialize(@origin : Vec3d = Vec3d.zero, @threshold : Float64 = 512.0)
      raise ArgumentError.new("FloatingOrigin threshold must be positive") unless @threshold.finite? && @threshold > 0.0
    end

    # Converts a double-precision world coordinate into local `Float32` render/physics space.
    def to_local(world : Vec3d) : Vec3
      (world - @origin).to_vec3
    end

    # Converts a local `Float32` coordinate back into double-precision world space.
    def to_world(local : Vec3) : Vec3d
      @origin + Vec3d.from_vec3(local)
    end

    # Checks *focus_world* against `#threshold`; when exceeded, snaps `#origin` to
    # *focus_world* and returns the delta (`new_origin - old_origin`) so callers can
    # shift active local `Float32` transforms and physics bodies by `-delta`.
    def recenter_if_needed(focus_world : Vec3d) : Vec3d?
      offset = focus_world - @origin
      return unless offset.length >= @threshold
      @origin = focus_world
      @shift_count += 1
      offset
    end
  end
end
