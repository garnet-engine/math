require "./matrix"
require "./vec"
require "./size"

# Represents a four-by-four single-precision transformation matrix.
struct Garnet::Math::Mat4
  include Garnet::Math::Matrix(Float32)
  
  fields :a1, :a2, :a3, :a4,
         :b1, :b2, :b3, :b4,
         :c1, :c2, :c3, :c4,
         :d1, :d2, :d3, :d4

  def row_size
    4
  end

  def column_size
    4
  end

  # Returns the element at *row* and *column* without the generic index path.
  @[AlwaysInline]
  def [](row : Int, column : Int) : Float32
    raise IndexError.new unless 0 <= row < 4 && 0 <= column < 4
    @buffer.unsafe_fetch(row + column * 4)
  end

  # Returns the translation column as a vector.
  def translation : Vec3
    Vec3.new(@buffer.unsafe_fetch(12), @buffer.unsafe_fetch(13), @buffer.unsafe_fetch(14))
  end

  # Returns the 2D translation (X and Y of the translation column).
  def translation_2d : Tuple(Float32, Float32)
    {@buffer.unsafe_fetch(12), @buffer.unsafe_fetch(13)}
  end

  # Returns the 2D translation (X and Y of the translation column) as a `Vec2`.
  def translation_xy : Vec2
    Vec2.new(@buffer.unsafe_fetch(12), @buffer.unsafe_fetch(13))
  end

  # Builds a translation matrix.
  def self.translation(offset : Vec3) : self
    identity.translate(offset.x, offset.y, offset.z)
  end

  # :ditto:
  def self.translation(offset : Vec2) : self
    identity.translate(offset.x, offset.y)
  end

  # Translates by *offset* (applied before this matrix, like `#translate(x, y, z)`).
  def translate(offset : Vec3) : self
    translate(offset.x, offset.y, offset.z)
  end

  # Translates by *offset* in the XY plane.
  def translate(offset : Vec2) : self
    translate(offset.x, offset.y)
  end

  # Scales by *factors* per axis.
  def scale(factors : Vec3) : self
    scale(factors.x, factors.y, factors.z)
  end

  # Scales by *factors* in the XY plane.
  def scale(factors : Vec2) : self
    scale(factors.x, factors.y)
  end

  # Transforms a point (W = 1), dividing by the resulting W when it is not one.
  def transform_point(point : Vec3) : Vec3
    x, y, z, w = transform(point.x, point.y, point.z, 1_f32)
    w == 1_f32 || w == 0_f32 ? Vec3.new(x, y, z) : Vec3.new(x / w, y / w, z / w)
  end

  # Transforms a 2D point in the XY plane (Z = 0, W = 1).
  def transform_point(point : Vec2) : Vec2
    x, y, _, _ = transform(point.x, point.y, 0_f32, 1_f32)
    Vec2.new(x, y)
  end

  # Transforms a direction (W = 0), ignoring translation.
  def transform_direction(direction : Vec3) : Vec3
    x, y, z, _ = transform(direction.x, direction.y, direction.z, 0_f32)
    Vec3.new(x, y, z)
  end

  # Builds a 2D object matrix at *position* whose +X axis points at *target*.
  #
  # This is the 2D counterpart of `.facing`: a sprite drawn facing +X turns
  # toward *target*. Raises `ArgumentError` when the points coincide.
  def self.look_at_2d(position : Vec2, target : Vec2) : self
    direction = (target - position).normalized? || raise ArgumentError.new("Expected distinct 2D look-at points")
    identity.translate(position.x, position.y).rotate_z(::Math.atan2(direction.y, direction.x).to_f32)
  end

  # Returns the rotation of a 2D affine matrix's X axis, in radians.
  def rotation_2d : Float32
    ::Math.atan2(@buffer.unsafe_fetch(1), @buffer.unsafe_fetch(0)).to_f32
  end

  # Returns the lengths of a 2D affine matrix's X and Y axes.
  def scale_2d : Tuple(Float32, Float32)
    a, b = @buffer.unsafe_fetch(0), @buffer.unsafe_fetch(1)
    c, d = @buffer.unsafe_fetch(4), @buffer.unsafe_fetch(5)
    sx = ::Math.sqrt(a * a + b * b).to_f32
    sy = ::Math.sqrt(c * c + d * d).to_f32
    sy = -sy if a * d - b * c < 0
    {sx, sy}
  end

  # :ditto:
  def translate(x : Number, y : Number, z : Number) : self
    translate(x.to_f32, y.to_f32, z.to_f32)
  end

  # :ditto:
  def scale(x : Number, y : Number, z : Number) : self
    scale(x.to_f32, y.to_f32, z.to_f32)
  end

  # :ditto:
  def translate(dx : Number, dy : Number)
    translate(dx.to_f32, dy.to_f32)
  end

  # :ditto:
  def scale(x : Number, y : Number)
    scale(x.to_f32, y.to_f32)
  end

  # :ditto:
  def rotate_z(angle : Number)
    rotate_z(angle.to_f32)
  end

  # :ditto:
  def rotate_x(angle : Number) : self
    rotate_x(angle.to_f32)
  end

  # :ditto:
  def rotate_y(angle : Number) : self
    rotate_y(angle.to_f32)
  end

  # Builds an object-to-world matrix at *eye* whose -Z axis faces *target*.
  #
  # This is the inverse of the view matrix returned by `.look_at`.
  def self.facing(eye : Vec3, target : Vec3, up : Vec3 = Vec3.new(0_f32, 1_f32, 0_f32)) : self
    back = (eye - target).normalized? || raise ArgumentError.new("Expected a finite nonzero vector")
    right = up.cross(back).normalized? || raise ArgumentError.new("Expected a finite nonzero vector")
    vertical = back.cross(right)
    matrix = identity
    {right, vertical, back}.each_with_index do |axis, column|
      3.times { |row| matrix[row, column] = axis[row] }
    end
    matrix[0, 3], matrix[1, 3], matrix[2, 3] = eye.x, eye.y, eye.z
    matrix
  end

  # Right-handed projection, looking down -Z with clip depth in 0..w.
  def self.perspective(vertical_fov : Float32, aspect : Float32, near : Float32, far : Float32) : self
    unless {vertical_fov, aspect, near, far}.all?(&.finite?) &&
           0 < vertical_fov < ::Math::PI && aspect > 0 && 0 < near < far
      raise ArgumentError.new("Invalid perspective frustum")
    end

    focal = 1_f64 / ::Math.tan(vertical_fov.to_f64 / 2)
    depth = far.to_f64 / (near.to_f64 - far)
    projection = zero
    projection[0, 0] = (focal / aspect).to_f32
    projection[1, 1] = focal.to_f32
    projection[2, 2] = depth.to_f32
    projection[2, 3] = (near * depth).to_f32
    projection[3, 2] = -1_f32
    raise ArgumentError.new("Perspective frustum is out of range") unless projection.all?(&.finite?)
    projection
  end

  def translate(x : Float32, y : Float32, z : Float32) : self
    transform = self.class.identity
    transform[0, 3], transform[1, 3], transform[2, 3] = x, y, z
    self * transform
  end

  def scale(x : Float32, y : Float32, z : Float32) : self
    transform = self.class.identity
    transform[0, 0], transform[1, 1], transform[2, 2] = x, y, z
    self * transform
  end

  def rotate_x(angle : Float32) : self
    sine, cosine = ::Math.sin(angle), ::Math.cos(angle)
    transform = self.class.identity
    transform[1, 1], transform[1, 2] = cosine, -sine
    transform[2, 1], transform[2, 2] = sine, cosine
    self * transform
  end

  def rotate_y(angle : Float32) : self
    sine, cosine = ::Math.sin(angle), ::Math.cos(angle)
    transform = self.class.identity
    transform[0, 0], transform[0, 2] = cosine, sine
    transform[2, 0], transform[2, 2] = -sine, cosine
    self * transform
  end

  # Right-handed orthographic projection with clip depth in 0..w.
  def self.orthographic(width : Float32, height : Float32, near : Float32, far : Float32) : self
    unless {width, height, near, far}.all?(&.finite?) && width > 0 && height > 0 && 0 <= near < far
      raise ArgumentError.new("Invalid orthographic frustum")
    end
    result = identity
    depth = 1_f64 / (near.to_f64 - far)
    result[0, 0] = 2_f32 / width
    result[1, 1] = 2_f32 / height
    result[2, 2] = depth.to_f32
    result[2, 3] = (near * depth).to_f32
    raise ArgumentError.new("Orthographic frustum is out of range") unless result.all?(&.finite?)
    result
  end

  def self.look_at(eye : Vec3, target : Vec3, up : Vec3 = Vec3.new(0_f32, 1_f32, 0_f32)) : self
    back = (eye - target).normalized? || raise ArgumentError.new("Expected a finite nonzero vector")
    right = up.cross(back).normalized? || raise ArgumentError.new("Expected a finite nonzero vector")
    vertical = back.cross(right)
    matrix = identity
    {right, vertical, back}.each_with_index do |axis, row|
      3.times { |column| matrix[row, column] = axis[column] }
      matrix[row, 3] = -axis.dot(eye)
    end
    matrix
  end

  def affine_3d? : Bool
    self[3, 0] == 0 && self[3, 1] == 0 && self[3, 2] == 0 && self[3, 3] == 1 && all?(&.finite?)
  end

  def inverse_affine_3d? : self?
    return unless affine_3d?
    a, b, c = {self[0, 0], self[0, 1], self[0, 2]}.map(&.to_f64)
    d, e, f = {self[1, 0], self[1, 1], self[1, 2]}.map(&.to_f64)
    g, h, i = {self[2, 0], self[2, 1], self[2, 2]}.map(&.to_f64)
    inverse = {e*i - f*h, c*h - b*i, b*f - c*e,
               f*g - d*i, a*i - c*g, c*d - a*f,
               d*h - e*g, b*g - a*h, a*e - b*d}
    determinant = a*inverse[0] + b*inverse[3] + c*inverse[6]
    return if determinant == 0
    result = self.class.identity
    3.times do |row|
      3.times { |column| result[row, column] = (inverse[row * 3 + column] / determinant).to_f32 }
      result[row, 3] = -(result[row, 0]*self[0, 3] + result[row, 1]*self[1, 3] + result[row, 2]*self[2, 3])
    end
    result if result.all?(&.finite?)
  end

  # The general inverse (including projections), computed in double
  # precision, or nil when this matrix is singular or not finite.
  def inverse? : self?
    return unless all?(&.finite?)
    m = StaticArray(Float64, 16).new { |k| @buffer.unsafe_fetch(k).to_f64 }
    inv = StaticArray(Float64, 16).new(0.0)
    inv[0] = m[5]*m[10]*m[15] - m[5]*m[11]*m[14] - m[9]*m[6]*m[15] + m[9]*m[7]*m[14] + m[13]*m[6]*m[11] - m[13]*m[7]*m[10]
    inv[4] = -m[4]*m[10]*m[15] + m[4]*m[11]*m[14] + m[8]*m[6]*m[15] - m[8]*m[7]*m[14] - m[12]*m[6]*m[11] + m[12]*m[7]*m[10]
    inv[8] = m[4]*m[9]*m[15] - m[4]*m[11]*m[13] - m[8]*m[5]*m[15] + m[8]*m[7]*m[13] + m[12]*m[5]*m[11] - m[12]*m[7]*m[9]
    inv[12] = -m[4]*m[9]*m[14] + m[4]*m[10]*m[13] + m[8]*m[5]*m[14] - m[8]*m[6]*m[13] - m[12]*m[5]*m[10] + m[12]*m[6]*m[9]
    inv[1] = -m[1]*m[10]*m[15] + m[1]*m[11]*m[14] + m[9]*m[2]*m[15] - m[9]*m[3]*m[14] - m[13]*m[2]*m[11] + m[13]*m[3]*m[10]
    inv[5] = m[0]*m[10]*m[15] - m[0]*m[11]*m[14] - m[8]*m[2]*m[15] + m[8]*m[3]*m[14] + m[12]*m[2]*m[11] - m[12]*m[3]*m[10]
    inv[9] = -m[0]*m[9]*m[15] + m[0]*m[11]*m[13] + m[8]*m[1]*m[15] - m[8]*m[3]*m[13] - m[12]*m[1]*m[11] + m[12]*m[3]*m[9]
    inv[13] = m[0]*m[9]*m[14] - m[0]*m[10]*m[13] - m[8]*m[1]*m[14] + m[8]*m[2]*m[13] + m[12]*m[1]*m[10] - m[12]*m[2]*m[9]
    inv[2] = m[1]*m[6]*m[15] - m[1]*m[7]*m[14] - m[5]*m[2]*m[15] + m[5]*m[3]*m[14] + m[13]*m[2]*m[7] - m[13]*m[3]*m[6]
    inv[6] = -m[0]*m[6]*m[15] + m[0]*m[7]*m[14] + m[4]*m[2]*m[15] - m[4]*m[3]*m[14] - m[12]*m[2]*m[7] + m[12]*m[3]*m[6]
    inv[10] = m[0]*m[5]*m[15] - m[0]*m[7]*m[13] - m[4]*m[1]*m[15] + m[4]*m[3]*m[13] + m[12]*m[1]*m[7] - m[12]*m[3]*m[5]
    inv[14] = -m[0]*m[5]*m[14] + m[0]*m[6]*m[13] + m[4]*m[1]*m[14] - m[4]*m[2]*m[13] - m[12]*m[1]*m[6] + m[12]*m[2]*m[5]
    inv[3] = -m[1]*m[6]*m[11] + m[1]*m[7]*m[10] + m[5]*m[2]*m[11] - m[5]*m[3]*m[10] - m[9]*m[2]*m[7] + m[9]*m[3]*m[6]
    inv[7] = m[0]*m[6]*m[11] - m[0]*m[7]*m[10] - m[4]*m[2]*m[11] + m[4]*m[3]*m[10] + m[8]*m[2]*m[7] - m[8]*m[3]*m[6]
    inv[11] = -m[0]*m[5]*m[11] + m[0]*m[7]*m[9] + m[4]*m[1]*m[11] - m[4]*m[3]*m[9] - m[8]*m[1]*m[7] + m[8]*m[3]*m[5]
    inv[15] = m[0]*m[5]*m[10] - m[0]*m[6]*m[9] - m[4]*m[1]*m[10] + m[4]*m[2]*m[9] + m[8]*m[1]*m[6] - m[8]*m[2]*m[5]
    determinant = m[0]*inv[0] + m[1]*inv[4] + m[2]*inv[8] + m[3]*inv[12]
    return if determinant == 0
    result = self.class.new(StaticArray(Float32, 16).new { |k| (inv[k] / determinant).to_f32 })
    result if result.all?(&.finite?)
  end

  def transform(x : Float32, y : Float32, z : Float32, w : Float32 = 1_f32) : Tuple(Float32, Float32, Float32, Float32)
    {0, 1, 2, 3}.map { |row| self[row, 0]*x + self[row, 1]*y + self[row, 2]*z + self[row, 3]*w }
  end

  def *(other : self)
    a = @buffer
    b = other.@buffer
    res = StaticArray(Float32, 16).new(0_f32)
    4.times do |col|
      b0 = b.unsafe_fetch(col * 4)
      b1 = b.unsafe_fetch(col * 4 + 1)
      b2 = b.unsafe_fetch(col * 4 + 2)
      b3 = b.unsafe_fetch(col * 4 + 3)
      4.times do |row|
        res[row + col * 4] = a.unsafe_fetch(row) * b0 +
          a.unsafe_fetch(row + 4) * b1 +
          a.unsafe_fetch(row + 8) * b2 +
          a.unsafe_fetch(row + 12) * b3
      end
    end
    self.class.new(res)
  end

  # :nodoc:
  def initialize(@buffer : StaticArray(Float32, 16))
  end

  def transform(x : Float32, y : Float32)
    new_x = self[0, 0] * x + self[0, 1] * y + self[0, 3]
    new_y = self[1, 0] * x + self[1, 1] * y + self[1, 3]

    {new_x, new_y}
  end

  def inverse_affine_2d? : self?
    return unless self[0, 2] == 0 && self[1, 2] == 0 &&
                  self[2, 0] == 0 && self[2, 1] == 0 && self[2, 2] == 1 && self[2, 3] == 0 &&
                  self[3, 0] == 0 && self[3, 1] == 0 && self[3, 2] == 0 && self[3, 3] == 1
    a, b, c, d = self[0, 0].to_f64, self[0, 1].to_f64, self[1, 0].to_f64, self[1, 1].to_f64
    x, y = self[0, 3].to_f64, self[1, 3].to_f64
    det = a * d - b * c
    return unless det.finite? && det != 0
    values = {d / det, -b / det, -c / det, a / det, (b * y - d * x) / det, (c * x - a * y) / det}.map(&.to_f32)
    return unless values.all?(&.finite?)
    result = self.class.identity
    result[0, 0], result[0, 1], result[1, 0], result[1, 1], result[0, 3], result[1, 3] = values
    result
  end

  def translate(dx : Float32, dy : Float32)
    clone.translate!(dx, dy)
  end
  def translate!(dx : Float32, dy : Float32)
    self[0, 3] = self[0, 0] * dx + self[0, 1] * dy + self[0, 3]
    self[1, 3] = self[1, 0] * dx + self[1, 1] * dy + self[1, 3]
    self[2, 3] = self[2, 0] * dx + self[2, 1] * dy + self[2, 3]
    self[3, 3] = self[3, 0] * dx + self[3, 1] * dy + self[3, 3]

    self
  end

  def scale(x : Float32, y : Float32)
    clone.scale!(x, y)
  end
  def scale!(x : Float32, y : Float32)
    self[0, 0] *= x
    self[1, 0] *= x
    self[2, 0] *= x
    self[3, 0] *= x

    self[0, 1] *= y
    self[1, 1] *= y
    self[2, 1] *= y
    self[3, 1] *= y

    self
  end

  def rotate_z(angle : Float32)
    clone.rotate_z!(angle)
  end
  def rotate_z!(angle : Float32)
    sin = ::Math.sin(angle)
    cos = ::Math.cos(angle)

    tmp_00 = self[0, 0]
    tmp_01 = self[0, 1]
    tmp_02 = self[0, 2]
    tmp_03 = self[0, 3]

    tmp_10 = self[1, 0]
    tmp_11 = self[1, 1]
    tmp_12 = self[1, 2]
    tmp_13 = self[1, 3]

    tmp_20 = self[2, 0]
    tmp_21 = self[2, 1]
    tmp_22 = self[2, 2]
    tmp_23 = self[2, 3]

    tmp_30 = self[3, 0]
    tmp_31 = self[3, 1]
    tmp_32 = self[3, 2]
    tmp_33 = self[3, 3]

    self[0, 0] = tmp_00 * cos + tmp_01 * sin
    self[1, 0] = tmp_10 * cos + tmp_11 * sin
    self[2, 0] = tmp_20 * cos + tmp_21 * sin
    self[3, 0] = tmp_30 * cos + tmp_31 * sin

    self[0, 1] = -tmp_00 * sin + tmp_01 * cos
    self[1, 1] = -tmp_10 * sin + tmp_11 * cos
    self[2, 1] = -tmp_20 * sin + tmp_21 * cos
    self[3, 1] = -tmp_30 * sin + tmp_31 * cos

    self
  end
end
