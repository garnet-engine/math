module Garnet::Math
  # A single-precision 4D vector (value type) used for homogeneous coordinates,
  # shader parameters, and RGBA/XYZW uniforms.
  struct Vec4
    include Indexable(Float32)

    getter x : Float32
    getter y : Float32
    getter z : Float32
    getter w : Float32

    def initialize(@x : Float32 = 0_f32, @y : Float32 = 0_f32, @z : Float32 = 0_f32, @w : Float32 = 0_f32)
    end

    def self.new(x : Number, y : Number, z : Number, w : Number) : self
      new(x.to_f32, y.to_f32, z.to_f32, w.to_f32)
    end

    def self.zero : self
      new(0_f32, 0_f32, 0_f32, 0_f32)
    end

    def self.one : self
      new(1_f32, 1_f32, 1_f32, 1_f32)
    end

    def size : Int32
      4
    end

    def unsafe_fetch(index : Int) : Float32
      case index
      when 0 then @x
      when 1 then @y
      when 2 then @z
      else        @w
      end
    end

    def copy_with(x : Number = @x, y : Number = @y, z : Number = @z, w : Number = @w) : self
      self.class.new(x, y, z, w)
    end

    def +(other : self) : self
      self.class.new(@x + other.x, @y + other.y, @z + other.z, @w + other.w)
    end

    def -(other : self) : self
      self.class.new(@x - other.x, @y - other.y, @z - other.z, @w - other.w)
    end

    def *(other : Number) : self
      s = other.to_f32
      self.class.new(@x * s, @y * s, @z * s, @w * s)
    end

    def dot(other : self) : Float32
      @x * other.x + @y * other.y + @z * other.z + @w * other.w
    end

    def finite? : Bool
      @x.finite? && @y.finite? && @z.finite? && @w.finite?
    end
  end
end
