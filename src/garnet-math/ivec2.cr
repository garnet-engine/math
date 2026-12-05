module Garnet::Math
  # A 2D signed 32-bit integer vector used for tile coordinates, grid cells,
  # and pixel dimensions.
  struct IVec2
    include Indexable(Int32)

    getter x : Int32
    getter y : Int32

    def initialize(@x : Int32 = 0, @y : Int32 = 0)
    end

    def self.new(x : Int, y : Int) : self
      new(x.to_i32, y.to_i32)
    end

    def self.zero : self
      new(0, 0)
    end

    def self.one : self
      new(1, 1)
    end

    def size : Int32
      2
    end

    def unsafe_fetch(index : Int) : Int32
      index == 0 ? @x : @y
    end

    def copy_with(x : Int = @x, y : Int = @y) : self
      self.class.new(x, y)
    end

    def +(other : self) : self
      self.class.new(@x + other.x, @y + other.y)
    end

    def -(other : self) : self
      self.class.new(@x - other.x, @y - other.y)
    end

    def - : self
      self.class.new(-@x, -@y)
    end

    def *(other : Int) : self
      self.class.new(@x * other.to_i32, @y * other.to_i32)
    end

    def to_vec2 : Vec2
      Vec2.new(@x.to_f32, @y.to_f32)
    end
  end
end
