require "spec"
require "../src/garnet-math"

private alias VM = Garnet::Math

describe VM::Vec2 do
  it "accepts any Number and defaults to zero" do
    VM::Vec2.new(3, 4.5).should eq(VM::Vec2.new(3_f32, 4.5_f32))
    VM::Vec2.new.should eq(VM::Vec2.zero)
    VM::Vec2.new(x: 1, y: 2).y.should eq(2_f32)
    VM::Vec2.splat(2).should eq(VM::Vec2.new(2, 2))
  end

  it "does arithmetic with vectors and Number scalars" do
    a = VM::Vec2.new(1, 2)
    b = VM::Vec2.new(3, 5)
    (a + b).should eq(VM::Vec2.new(4, 7))
    (b - a).should eq(VM::Vec2.new(2, 3))
    (a * 2).should eq(VM::Vec2.new(2, 4))
    (a * 0.5).should eq(VM::Vec2.new(0.5, 1))
    (a * b).should eq(VM::Vec2.new(3, 10))
    (b / 2).should eq(VM::Vec2.new(1.5, 2.5))
    (-a).should eq(VM::Vec2.new(-1, -2))
    a.dot(b).should eq(13_f32)
    a.cross(b).should eq(-1_f32)
  end

  it "measures, normalizes and interpolates" do
    v = VM::Vec2.new(3, 4)
    v.length.should eq(5_f32)
    v.length_squared.should eq(25_f32)
    v.normalized.should eq(VM::Vec2.new(0.6, 0.8))
    VM::Vec2.zero.normalized.should eq(VM::Vec2.zero)
    VM::Vec2.zero.normalized?.should be_nil
    VM::Vec2.zero.lerp(v, 0.5).should eq(VM::Vec2.new(1.5, 2))
    VM::Vec2.zero.distance(v).should eq(5_f32)
  end

  it "rotates and reports angles" do
    turned = VM::Vec2.new(1, 0).rotate(::Math::PI / 2)
    turned.x.should be_close(0_f32, 1e-6)
    turned.y.should be_close(1_f32, 1e-6)
    VM::Vec2.new(0, 2).angle.should be_close(::Math::PI / 2, 1e-6)
    VM::Vec2.from_angle(0, 3).should eq(VM::Vec2.new(3, 0))
    VM::Vec2.new(1, 2).perpendicular.should eq(VM::Vec2.new(-2, 1))
  end

  it "destructures and indexes like a tuple" do
    x, y = VM::Vec2.new(7, 8)
    {x, y}.should eq({7_f32, 8_f32})
    VM::Vec2.new(7, 8)[1].should eq(8_f32)
    VM::Vec2.new(7, 8).to_tuple.should eq({7_f32, 8_f32})
  end

  it "keeps Vector2D and Point as aliases" do
    VM::Vector2D.should eq(VM::Vec2)
    VM::Point.new(1, 2).should eq(VM::Vec2.new(1, 2))
    VM::Vec2.new(1, 2).inspect.should eq("Garnet::Math::Vec2(x: 1.0, y: 2.0)")
  end
end

describe VM::Vec3 do
  it "accepts any Number and does arithmetic" do
    a = VM::Vec3.new(1, 2, 3)
    (a + VM::Vec3.one).should eq(VM::Vec3.new(2, 3, 4))
    (a * 2).should eq(VM::Vec3.new(2, 4, 6))
    (a / 2).should eq(VM::Vec3.new(0.5, 1, 1.5))
    a.dot(a).should eq(14_f32)
    VM::Vec3.right.cross(VM::Vec3.up).should eq(VM::Vec3.new(0, 0, 1))
    a.xy.should eq(VM::Vec2.new(1, 2))
    VM::Vec2.new(1, 2).to_vec3(3).should eq(a)
  end

  it "normalizes safely" do
    VM::Vec3.new(0, 3, 4).normalized.should eq(VM::Vec3.new(0, 0.6, 0.8))
    VM::Vec3.zero.normalized.should eq(VM::Vec3.zero)
    VM::Vec3.zero.normalized?.should be_nil
    VM::Vec3.zero.lerp(VM::Vec3.new(2, 4, 6), 0.5).should eq(VM::Vec3.new(1, 2, 3))
  end

  it "keeps Vector3D as an alias" do
    VM::Vector3D.should eq(VM::Vec3)
  end
end

describe VM::Mat4 do
  it "translates, scales and transforms with vectors" do
    m = VM::Mat4.translation(VM::Vec3.new(1, 2, 3))
    m.translation.should eq(VM::Vec3.new(1, 2, 3))
    m.translation_xy.should eq(VM::Vec2.new(1, 2))
    m.transform_point(VM::Vec3.zero).should eq(VM::Vec3.new(1, 2, 3))
    m.transform_direction(VM::Vec3.one).should eq(VM::Vec3.one)
    VM::Mat4.identity.scale(VM::Vec2.new(2, 3)).transform_point(VM::Vec2.one).should eq(VM::Vec2.new(2, 3))
  end

  it "builds a 2D look-at whose +X faces the target" do
    m = VM::Mat4.look_at_2d(VM::Vec2.new(1, 1), VM::Vec2.new(1, 5))
    tip = m.transform_point(VM::Vec2.new(1, 0))
    tip.x.should be_close(1_f32, 1e-5)
    tip.y.should be_close(2_f32, 1e-5)
    expect_raises(ArgumentError) { VM::Mat4.look_at_2d(VM::Vec2.one, VM::Vec2.one) }
  end

  it "still rejects degenerate 3D look-at" do
    expect_raises(ArgumentError) { VM::Mat4.look_at(VM::Vec3.one, VM::Vec3.one) }
  end
end

describe "Garnet::Math::Vec3#[]=" do
  it "replaces one component of a local copy" do
    v = Garnet::Math::Vec3.one
    v[1] = 5
    v.should eq(Garnet::Math::Vec3.new(1, 5, 1))
  end
end
