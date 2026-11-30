require "./mat4"

module Garnet::Math
  struct Bounds3D
    getter minimum : Vec3, maximum : Vec3

    def initialize(@minimum, @maximum)
      unless {0, 1, 2}.all? { |axis| minimum[axis].finite? && maximum[axis].finite? && minimum[axis] <= maximum[axis] }
        raise ArgumentError.new("Expected ordered finite 3D bounds")
      end
    end

    def center : Vec3
      minimum * 0.5_f32 + maximum * 0.5_f32
    end

    # The bounds are in model space and the matrix maps model space to clip space.
    def intersects_clip?(matrix : Mat4) : Bool
      clip_outside_mask(matrix) == 0
    end

    # Bits identify clip planes that exclude every point of this box.
    def clip_outside_mask(matrix : Mat4) : Int32
      outside = 0b111111
      {minimum.x, maximum.x}.each do |x|
        {minimum.y, maximum.y}.each do |y|
          {minimum.z, maximum.z}.each do |z|
            px, py, pz, w = matrix.transform(x, y, z)
            mask = (px < -w ? 1 : 0) | (px > w ? 2 : 0) |
                   (py < -w ? 4 : 0) | (py > w ? 8 : 0) |
                   (pz < 0 ? 16 : 0) | (pz > w ? 32 : 0)
            outside &= mask
            return 0 if outside == 0
          end
        end
      end
      outside
    end
  end
end
