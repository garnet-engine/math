require "./quaternion"
require "./vec"

module Garnet::Math
  struct Quaternion
    # The identity rotation.
    def self.identity : self
      new
    end

    # :ditto:
    def self.axis_angle(axis : Vec3, radians : Number) : self
      axis_angle(axis, radians.to_f32)
    end

    # Rotation from Euler angles in radians, applied as yaw (Y), then pitch (X), then roll (Z).
    def self.euler(yaw : Number = 0, pitch : Number = 0, roll : Number = 0) : self
      axis_angle(Vec3.new(0_f32, 1_f32, 0_f32), yaw.to_f32) *
        axis_angle(Vec3.new(1_f32, 0_f32, 0_f32), pitch.to_f32) *
        axis_angle(Vec3.new(0_f32, 0_f32, 1_f32), roll.to_f32)
    end

    # Extracts the rotation of the upper 3x3 of *matrix*, ignoring scale.
    #
    # Degenerate (zero-scale) axes yield the identity rotation.
    def self.from_matrix(matrix : Mat4) : self
      columns = {0, 1, 2}.map do |column|
        x, y, z = matrix[0, column].to_f64, matrix[1, column].to_f64, matrix[2, column].to_f64
        length = ::Math.sqrt(x*x + y*y + z*z)
        return new unless length.finite? && length > 1e-12
        {x / length, y / length, z / length}
      end
      determinant = columns[0][0] * (columns[1][1] * columns[2][2] - columns[2][1] * columns[1][2]) -
                    columns[1][0] * (columns[0][1] * columns[2][2] - columns[2][1] * columns[0][2]) +
                    columns[2][0] * (columns[0][1] * columns[1][2] - columns[1][1] * columns[0][2])
      if determinant < 0
        columns = {columns[0].map(&.-), columns[1], columns[2]}
      end
      m00, m10, m20 = columns[0]
      m01, m11, m21 = columns[1]
      m02, m12, m22 = columns[2]
      trace = m00 + m11 + m22
      if trace > 0
        s = ::Math.sqrt(trace + 1.0) * 2
        new((m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s, 0.25 * s)
      elsif m00 > m11 && m00 > m22
        s = ::Math.sqrt(1.0 + m00 - m11 - m22) * 2
        new(0.25 * s, (m01 + m10) / s, (m02 + m20) / s, (m21 - m12) / s)
      elsif m11 > m22
        s = ::Math.sqrt(1.0 + m11 - m00 - m22) * 2
        new((m01 + m10) / s, 0.25 * s, (m12 + m21) / s, (m02 - m20) / s)
      else
        s = ::Math.sqrt(1.0 + m22 - m00 - m11) * 2
        new((m02 + m20) / s, (m12 + m21) / s, 0.25 * s, (m10 - m01) / s)
      end
    end

    # Rotation whose -Z axis points along *forward* with +Y as close to *up* as possible.
    #
    # Matches the camera convention: cameras look down their local -Z.
    def self.look_rotation(forward : Vec3, up : Vec3 = Vec3.new(0_f32, 1_f32, 0_f32)) : self
      from_matrix(Mat4.facing(Vec3.new(0_f32, 0_f32, 0_f32), forward, up))
    end

    # Composes rotations: `(a * b)` applies *b* first, then *a*.
    def *(other : self) : self
      self.class.new(
        w * other.x + x * other.w + y * other.z - z * other.y,
        w * other.y - x * other.z + y * other.w + z * other.x,
        w * other.z + x * other.y - y * other.x + z * other.w,
        w * other.w - x * other.x - y * other.y - z * other.z)
    end

    # Rotates *vector* by this quaternion.
    def rotate(vector : Vec3) : Vec3
      m = matrix
      x, y, z, _ = m.transform(vector.x, vector.y, vector.z, 0_f32)
      Vec3.new(x, y, z)
    end

    # Returns the inverse rotation.
    def conjugate : self
      self.class.new(-x, -y, -z, w)
    end
  end
end
