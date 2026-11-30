require "./mat4"

module Garnet::Math
  # Unit quaternion with a right-handed rotation and XYZW component order.
  struct Quaternion
    getter x : Float32, y : Float32, z : Float32, w : Float32

    def initialize(x = 0_f32, y = 0_f32, z = 0_f32, w = 1_f32)
      x, y, z, w = x.to_f64, y.to_f64, z.to_f64, w.to_f64
      length = ::Math.sqrt(x*x + y*y + z*z + w*w)
      raise ArgumentError.new("Expected a finite nonzero quaternion") unless length.finite? && length > 0
      @x, @y, @z, @w = (x / length).to_f32, (y / length).to_f32, (z / length).to_f32, (w / length).to_f32
    end

    def self.axis_angle(axis : Vec3, radians : Float32) : self
      unit = axis.normalized? || raise ArgumentError.new("Expected a finite nonzero vector")
      s, c = ::Math.sin(radians / 2_f32), ::Math.cos(radians / 2_f32)
      new(unit.x * s, unit.y * s, unit.z * s, c)
    end

    # Hamilton product: the rotation that applies `other` first, then `self`.
    def *(other : self) : self
      self.class.new(w * other.x + x * other.w + y * other.z - z * other.y,
        w * other.y - x * other.z + y * other.w + z * other.x,
        w * other.z + x * other.y - y * other.x + z * other.w,
        w * other.w - x * other.x - y * other.y - z * other.z)
    end

    def conjugate : self
      self.class.new(-x, -y, -z, w)
    end

    # Rotates a vector by this quaternion.
    def rotate(v : Vector3D) : Vector3D
      tx = 2_f32 * (y * v.dz - z * v.dy)
      ty = 2_f32 * (z * v.dx - x * v.dz)
      tz = 2_f32 * (x * v.dy - y * v.dx)
      Vector3D.new(v.dx + w * tx + (y * tz - z * ty), v.dy + w * ty + (z * tx - x * tz), v.dz + w * tz + (x * ty - y * tx))
    end

    def slerp(other : self, amount : Float32) : self
      dot = x * other.x + y * other.y + z * other.z + w * other.w
      sign = dot < 0 ? -1_f32 : 1_f32
      dot = dot.abs.clamp(0_f32, 1_f32)
      if dot > 0.9995_f32
        before, after = 1_f32 - amount, amount * sign
      else
        angle = ::Math.acos(dot)
        sine = ::Math.sin(angle)
        before = ::Math.sin((1_f32 - amount) * angle) / sine
        after = sign * ::Math.sin(amount * angle) / sine
      end
      self.class.new(x * before + other.x * after, y * before + other.y * after,
        z * before + other.z * after, w * before + other.w * after)
    end

    def matrix : Mat4
      xx, yy, zz = 2_f32*x*x, 2_f32*y*y, 2_f32*z*z
      xy, xz, yz = 2_f32*x*y, 2_f32*x*z, 2_f32*y*z
      wx, wy, wz = 2_f32*w*x, 2_f32*w*y, 2_f32*w*z
      result = Mat4.identity
      result[0, 0], result[0, 1], result[0, 2] = 1 - yy - zz, xy - wz, xz + wy
      result[1, 0], result[1, 1], result[1, 2] = xy + wz, 1 - xx - zz, yz - wx
      result[2, 0], result[2, 1], result[2, 2] = xz - wy, yz + wx, 1 - xx - yy
      result
    end
  end
end
