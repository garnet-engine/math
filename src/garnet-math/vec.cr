require "./size"

module Garnet::Math
  # A single-precision 2D vector or point (a value type).
  #
  # `Vec2` is the engine's one 2D vector type: positions, offsets, velocities
  # and directions all use it. Every constructor and scalar operator accepts any
  # `Number`, so `Vec2.new(3, 4) * 0.5` needs no `_f32` suffixes.
  #
  # ```
  # velocity = Garnet::Math::Vec2.new(3, 4)
  # velocity.length         # => 5.0
  # velocity.normalized * 2 # => Vec2(x: 1.2, y: 1.6)
  # ```
  #
  # A `Vec2` is `Indexable`, so `x, y = vector` destructures it and
  # `vector[0]` reads X. Replaces `Vector2D` (fields `dx`/`dy`), `Point` and
  # `Physics::Vec2`, which are now aliases.
  struct Vec2
    include Indexable(Float32)

    # The X component.
    getter x : Float32
    # The Y component.
    getter y : Float32

    # Creates a vector. Both components default to zero.
    def initialize(@x : Float32 = 0_f32, @y : Float32 = 0_f32)
    end

    # Creates a vector from any numeric components.
    def self.new(x : Number, y : Number) : self
      new(x.to_f32, y.to_f32)
    end

    # Creates a vector with both components set to *value*.
    def self.splat(value : Number) : self
      new(value.to_f32, value.to_f32)
    end

    # Creates a vector of *length* pointing at *radians* from +X (counter-clockwise when Y is up).
    def self.from_angle(radians : Number, length : Number = 1) : self
      angle = radians.to_f64
      new(::Math.cos(angle) * length.to_f64, ::Math.sin(angle) * length.to_f64)
    end

    # The zero vector.
    def self.zero : self
      new(0_f32, 0_f32)
    end

    # The vector with both components one.
    def self.one : self
      new(1_f32, 1_f32)
    end

    # Returns 2.
    def size : Int32
      2
    end

    # :nodoc:
    def unsafe_fetch(index : Int) : Float32
      index == 0 ? @x : @y
    end

    # Replaces the component at *index* (0 is X, 1 is Y) in this copy.
    def []=(index : Int, value : Number) : Float32
      case index
      when 0 then @x = value.to_f32
      when 1 then @y = value.to_f32
      else        raise IndexError.new
      end
    end

    # Returns a copy with the given components replaced.
    def copy_with(x : Number = @x, y : Number = @y) : self
      self.class.new(x, y)
    end

    # Adds component-wise.
    def +(other : self) : self
      self.class.new(@x + other.x, @y + other.y)
    end

    # Subtracts component-wise.
    def -(other : self) : self
      self.class.new(@x - other.x, @y - other.y)
    end

    # Offsets a point by a size (width along X, height along Y).
    def +(other : Size) : self
      self.class.new(@x + other.width, @y + other.height)
    end

    # Offsets a point back by a size.
    def -(other : Size) : self
      self.class.new(@x - other.width, @y - other.height)
    end

    # Negates both components.
    def - : self
      self.class.new(-@x, -@y)
    end

    # Scales by *scalar*.
    def *(scalar : Number) : self
      s = scalar.to_f32
      self.class.new(@x * s, @y * s)
    end

    # Multiplies component-wise.
    def *(other : self) : self
      self.class.new(@x * other.x, @y * other.y)
    end

    # Divides by *scalar*.
    def /(scalar : Number) : self
      s = scalar.to_f32
      self.class.new(@x / s, @y / s)
    end

    # Divides component-wise.
    def /(other : self) : self
      self.class.new(@x / other.x, @y / other.y)
    end

    # Returns the dot product.
    def dot(other : self) : Float32
      @x * other.x + @y * other.y
    end

    # :ditto:
    def **(other : self) : Float32
      dot(other)
    end

    # Returns the Z component of the 3D cross product (positive when *other*
    # is counter-clockwise from this vector with Y up).
    def cross(other : self) : Float32
      @x * other.y - @y * other.x
    end

    # Returns the squared length, avoiding a square root.
    def length_squared : Float32
      @x * @x + @y * @y
    end

    # Returns the Euclidean length.
    def length : Float32
      ::Math.hypot(@x.to_f64, @y.to_f64).to_f32
    end

    # Returns the distance to *other*.
    def distance(other : self) : Float32
      (self - other).length
    end

    # Returns the squared distance to *other*.
    def distance_squared(other : self) : Float32
      (self - other).length_squared
    end

    # Returns a unit vector in the same direction, or this vector unchanged
    # when its length is zero or not finite.
    def normalized : self
      normalized? || self
    end

    # Returns a unit vector in the same direction, or `nil` when the length
    # is zero or not finite.
    def normalized? : self?
      length = ::Math.hypot(@x.to_f64, @y.to_f64)
      return nil unless length.finite? && length > 0
      self.class.new(@x / length, @y / length)
    end

    # Interpolates linearly toward *other*. *t* is not clamped.
    def lerp(other : self, t : Number) : self
      t = t.to_f32
      self.class.new(@x + (other.x - @x) * t, @y + (other.y - @y) * t)
    end

    # Returns the angle from +X in radians, in `-π..π`.
    def angle : Float32
      ::Math.atan2(@y, @x).to_f32
    end

    # Rotates by *radians* (counter-clockwise when Y is up).
    def rotate(radians : Number) : self
      return self if radians == 0
      c, s = ::Math.cos(radians.to_f64), ::Math.sin(radians.to_f64)
      self.class.new(@x * c - @y * s, @x * s + @y * c)
    end

    # Returns the vector rotated a quarter turn counter-clockwise: `(-y, x)`.
    def perpendicular : self
      self.class.new(-@y, @x)
    end

    # Returns the component-wise absolute value.
    def abs : self
      self.class.new(@x.abs, @y.abs)
    end

    # Returns the component-wise minimum.
    def min(other : self) : self
      self.class.new({@x, other.x}.min, {@y, other.y}.min)
    end

    # Returns the component-wise maximum.
    def max(other : self) : self
      self.class.new({@x, other.x}.max, {@y, other.y}.max)
    end

    # Clamps each component between *low* and *high*.
    def clamp(low : self, high : self) : self
      self.class.new(@x.clamp(low.x, high.x), @y.clamp(low.y, high.y))
    end

    # Reports whether both components are zero.
    def zero? : Bool
      @x == 0 && @y == 0
    end

    # Reports whether both components are finite.
    def finite? : Bool
      @x.finite? && @y.finite?
    end

    # Returns the components as a tuple.
    def to_tuple : Tuple(Float32, Float32)
      {@x, @y}
    end

    # Extends to 3D with *z*.
    def to_vec3(z : Number = 0) : Vec3
      Vec3.new(@x, @y, z.to_f32)
    end

    # Equality compares components exactly.
    def ==(other : self) : Bool
      @x == other.x && @y == other.y
    end

    # :nodoc:
    def ==(other) : Bool
      false
    end

    # :nodoc:
    def hash(hasher)
      hasher = @x.hash(hasher)
      @y.hash(hasher)
    end

    # Writes `Garnet::Math::Vec2(x: 1.0, y: 2.0)`.
    def inspect(io : IO) : Nil
      io << "Garnet::Math::Vec2(x: " << @x.to_f64 << ", y: " << @y.to_f64 << ')'
    end

    # :ditto:
    def to_s(io : IO) : Nil
      inspect(io)
    end

    # Legacy accessor for `Vector2D` callers.
    @[Deprecated("Use `#x`.")]
    def dx : Float32
      @x
    end

    # Legacy accessor for `Vector2D` callers.
    @[Deprecated("Use `#y`.")]
    def dy : Float32
      @y
    end
  end

  # A single-precision 3D vector (a value type).
  #
  # 3D is right-handed and Y-up; cameras look down -Z. Constructors and scalar
  # operators accept any `Number`. Replaces `Vector3D` (fields `dx`/`dy`/`dz`),
  # which is now an alias.
  #
  # ```
  # up = Garnet::Math::Vec3.new(0, 1, 0)
  # forward = Garnet::Math::Vec3.new(0, 0, -1)
  # right = forward.cross(up) # => Vec3(x: 1.0, y: 0.0, z: 0.0)
  # ```
  struct Vec3
    include Indexable(Float32)

    # The X component.
    getter x : Float32
    # The Y component.
    getter y : Float32
    # The Z component.
    getter z : Float32

    # Creates a vector. All components default to zero.
    def initialize(@x : Float32 = 0_f32, @y : Float32 = 0_f32, @z : Float32 = 0_f32)
    end

    # Creates a vector from any numeric components.
    def self.new(x : Number, y : Number, z : Number) : self
      new(x.to_f32, y.to_f32, z.to_f32)
    end

    # Creates a vector with every component set to *value*.
    def self.splat(value : Number) : self
      new(value.to_f32, value.to_f32, value.to_f32)
    end

    # The zero vector.
    def self.zero : self
      new(0_f32, 0_f32, 0_f32)
    end

    # The vector with every component one.
    def self.one : self
      new(1_f32, 1_f32, 1_f32)
    end

    # The +Y (up) unit vector.
    def self.up : self
      new(0_f32, 1_f32, 0_f32)
    end

    # The -Z (forward, camera-facing) unit vector.
    def self.forward : self
      new(0_f32, 0_f32, -1_f32)
    end

    # The +X (right) unit vector.
    def self.right : self
      new(1_f32, 0_f32, 0_f32)
    end

    # Returns 3.
    def size : Int32
      3
    end

    # :nodoc:
    def unsafe_fetch(index : Int) : Float32
      case index
      when 0 then @x
      when 1 then @y
      else        @z
      end
    end

    # Replaces the component at *index* (0 is X, 1 is Y, 2 is Z) in this copy.
    def []=(index : Int, value : Number) : Float32
      case index
      when 0 then @x = value.to_f32
      when 1 then @y = value.to_f32
      when 2 then @z = value.to_f32
      else        raise IndexError.new
      end
    end

    # Returns a copy with the given components replaced.
    def copy_with(x : Number = @x, y : Number = @y, z : Number = @z) : self
      self.class.new(x, y, z)
    end

    # Adds component-wise.
    def +(other : self) : self
      self.class.new(@x + other.x, @y + other.y, @z + other.z)
    end

    # Subtracts component-wise.
    def -(other : self) : self
      self.class.new(@x - other.x, @y - other.y, @z - other.z)
    end

    # Negates every component.
    def - : self
      self.class.new(-@x, -@y, -@z)
    end

    # Scales by *scalar*.
    def *(scalar : Number) : self
      s = scalar.to_f32
      self.class.new(@x * s, @y * s, @z * s)
    end

    # Multiplies component-wise.
    def *(other : self) : self
      self.class.new(@x * other.x, @y * other.y, @z * other.z)
    end

    # Divides by *scalar*.
    def /(scalar : Number) : self
      s = scalar.to_f32
      self.class.new(@x / s, @y / s, @z / s)
    end

    # Divides component-wise.
    def /(other : self) : self
      self.class.new(@x / other.x, @y / other.y, @z / other.z)
    end

    # Returns the dot product.
    def dot(other : self) : Float32
      @x * other.x + @y * other.y + @z * other.z
    end

    # :ditto:
    def **(other : self) : Float32
      dot(other)
    end

    # Returns the right-handed cross product.
    def cross(other : self) : self
      self.class.new(@y * other.z - @z * other.y, @z * other.x - @x * other.z, @x * other.y - @y * other.x)
    end

    # Returns the squared length, avoiding a square root.
    def length_squared : Float32
      @x * @x + @y * @y + @z * @z
    end

    # Returns the Euclidean length.
    def length : Float32
      ::Math.sqrt(@x.to_f64 ** 2 + @y.to_f64 ** 2 + @z.to_f64 ** 2).to_f32
    end

    # Returns the distance to *other*.
    def distance(other : self) : Float32
      (self - other).length
    end

    # Returns the squared distance to *other*.
    def distance_squared(other : self) : Float32
      (self - other).length_squared
    end

    # Returns a unit vector in the same direction, or this vector unchanged
    # when its length is zero or not finite.
    #
    # Use `#normalized?` to detect the degenerate case.
    def normalized : self
      normalized? || self
    end

    # Returns a unit vector in the same direction, or `nil` when the length
    # is zero or not finite.
    def normalized? : self?
      x, y, z = @x.to_f64, @y.to_f64, @z.to_f64
      length = ::Math.sqrt(x*x + y*y + z*z)
      return nil unless length.finite? && length > 0
      self.class.new(x / length, y / length, z / length)
    end

    # Interpolates linearly toward *other*. *t* is not clamped.
    def lerp(other : self, t : Number) : self
      t = t.to_f32
      self.class.new(@x + (other.x - @x) * t, @y + (other.y - @y) * t, @z + (other.z - @z) * t)
    end

    # Returns the component-wise absolute value.
    def abs : self
      self.class.new(@x.abs, @y.abs, @z.abs)
    end

    # Returns the component-wise minimum.
    def min(other : self) : self
      self.class.new({@x, other.x}.min, {@y, other.y}.min, {@z, other.z}.min)
    end

    # Returns the component-wise maximum.
    def max(other : self) : self
      self.class.new({@x, other.x}.max, {@y, other.y}.max, {@z, other.z}.max)
    end

    # Reports whether every component is zero.
    def zero? : Bool
      @x == 0 && @y == 0 && @z == 0
    end

    # Reports whether every component is finite.
    def finite? : Bool
      @x.finite? && @y.finite? && @z.finite?
    end

    # Returns the X and Y components.
    def xy : Vec2
      Vec2.new(@x, @y)
    end

    # Returns the components as a tuple.
    def to_tuple : Tuple(Float32, Float32, Float32)
      {@x, @y, @z}
    end

    # Equality compares components exactly.
    def ==(other : self) : Bool
      @x == other.x && @y == other.y && @z == other.z
    end

    # :nodoc:
    def ==(other) : Bool
      false
    end

    # :nodoc:
    def hash(hasher)
      hasher = @x.hash(hasher)
      hasher = @y.hash(hasher)
      @z.hash(hasher)
    end

    # Writes `Garnet::Math::Vec3(x: 1.0, y: 2.0, z: 3.0)`.
    def inspect(io : IO) : Nil
      io << "Garnet::Math::Vec3(x: " << @x.to_f64 << ", y: " << @y.to_f64 << ", z: " << @z.to_f64 << ')'
    end

    # :ditto:
    def to_s(io : IO) : Nil
      inspect(io)
    end

    # Legacy accessor for `Vector3D` callers.
    @[Deprecated("Use `#x`.")]
    def dx : Float32
      @x
    end

    # Legacy accessor for `Vector3D` callers.
    @[Deprecated("Use `#y`.")]
    def dy : Float32
      @y
    end

    # Legacy accessor for `Vector3D` callers.
    @[Deprecated("Use `#z`.")]
    def dz : Float32
      @z
    end
  end

  # Deprecated name of `Vec2`.
  @[Deprecated("Use `Garnet::Math::Vec2` (fields `x`/`y`).")]
  alias Vector2D = Vec2

  # Deprecated name of `Vec3`.
  @[Deprecated("Use `Garnet::Math::Vec3` (fields `x`/`y`/`z`).")]
  alias Vector3D = Vec3

  # Deprecated name of `Vec2` when used as a position.
  @[Deprecated("Use `Garnet::Math::Vec2`.")]
  alias Point = Vec2
end
