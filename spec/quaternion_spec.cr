require "spec"
require "../src/garnet-math"

private alias QM = Garnet::Math

describe QM::Quaternion do
  it "round-trips a rotation through a scaled matrix" do
    rotation = QM::Quaternion.euler(yaw: 0.4, pitch: -0.3, roll: 1.2)
    matrix = rotation.matrix.scale(2_f32, 3_f32, 4_f32)
    recovered = QM::Quaternion.from_matrix(matrix)
    4.times { |r| 4.times { |c| recovered.matrix[r, c].should be_close(rotation.matrix[r, c], 1e-5) } }
  end

  it "points -Z along the look direction and composes rotations" do
    look = QM::Quaternion.look_rotation(QM::Vec3.new(1, 0, 0))
    forward = look.rotate(QM::Vec3.new(0, 0, -1))
    forward.x.should be_close(1_f32, 1e-5)
    quarter = QM::Quaternion.axis_angle(QM::Vec3.new(0, 1, 0), Math::PI / 2)
    half = quarter * quarter
    half.rotate(QM::Vec3.new(1, 0, 0)).x.should be_close(-1_f32, 1e-5)
    (quarter * quarter.conjugate).w.abs.should be_close(1_f32, 1e-6)
  end
end

describe QM::Mat4 do
  it "accepts Number arguments and exposes translation" do
    matrix = QM::Mat4.identity.translate(1, 2, 3).scale(2, 2, 2)
    matrix.translation.should eq(QM::Vec3.new(1, 2, 3))
    QM::Mat4.identity.translate(4, 5).translation_2d.should eq({4_f32, 5_f32})
    rotated = QM::Mat4.identity.rotate_z(0.5).scale(2, 3)
    rotated.rotation_2d.should be_close(0.5_f32, 1e-6)
    rotated.scale_2d[1].should be_close(3_f32, 1e-5)
  end

  it "builds a facing matrix that inverts look_at" do
    eye = QM::Vec3.new(1, 2, 3)
    target = QM::Vec3.new(0, 0, 0)
    product = QM::Mat4.look_at(eye, target) * QM::Mat4.facing(eye, target)
    4.times { |r| 4.times { |c| product[r, c].should be_close(r == c ? 1_f32 : 0_f32, 1e-5) } }
  end
end
