require "./quaternion"

module Garnet::Math
  struct Transform3D
    getter position : Vec3, orientation : Quaternion, scale : Vec3

    def initialize(@position = Vec3.new, @orientation = Quaternion.new, @scale = Vec3.one)
      raise ArgumentError.new("Expected finite 3D translation and scale") unless position.all?(&.finite?) && scale.all?(&.finite?)
    end

    def matrix : Mat4
      Mat4.identity.translate(position.x, position.y, position.z) * orientation.matrix.scale(scale.x, scale.y, scale.z)
    end
  end
end
