require "./matrix"
require "./vec"
require "./size"

struct Garnet::Math::Rect
  include Garnet::Math::Matrix(Float32)
  
  fields :x, :y, :width, :height

  def self.new(x : Float32, y : Float32, width : Float32, height : Float32)
    vector = new
    vector.x = x
    vector.y = y
    vector.width = width
    vector.height = height
    vector
  end

  def self.new(origin : Vec2, dimensions : Size)
    new origin.x, origin.y, dimensions.width, dimensions.height
  end

  # Creates a rectangle from any numeric components.
  def self.new(x : Number, y : Number, width : Number, height : Number)
    new x.to_f32, y.to_f32, width.to_f32, height.to_f32
  end

  # The corner at `x`, `y`.
  def origin : Vec2
    Vec2.new(x, y)
  end

  # The center point.
  def center : Vec2
    Vec2.new(x + width / 2, y + height / 2)
  end

  def dimensions
    Size.new(width, height)
  end

  def contains?(point : Vec2)
    x <= point.x &&
      y <= point.y &&
      point.x <= x + width &&
      point.y <= y + height
  end

  def contains?(rect : self)
    contains?(rect.origin) && contains?(rect.origin + rect.dimensions)
  end

  def grow(dimensions : Size)
    grow dimensions.width, dimensions.height
  end

  def grow(size : Float32)
    grow size, size
  end

  def grow(grow_width : Float32, grow_height : Float32)
    self.class.new(
      x - grow_width,
      y - grow_height,
      width + 2 * grow_width,
      height + 2 * grow_height
    )
  end

  def left
    x
  end

  def right
    x + width
  end

  def bottom
    y
  end

  def top
    y + height
  end

  def intersects?(other : self)
    left < other.right &&
      right > other.left &&
      bottom < other.top &&
      top > other.bottom
  end

  def inspect(io)
    io << self.class.name << '('
    io << "origin: " << origin
    io << ", size: " << dimensions
    io << ')'
  end
end
