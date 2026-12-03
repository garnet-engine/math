require "spec"
require "../src/garnet-math"

describe "Garnet::Math large-world coordinates and FloatingOrigin (W1)" do
  it "preserves sub-millimeter local precision at 1,000,000 meters via FloatingOrigin" do
    far_origin = Garnet::Math::Vec3d.new(1_000_000.0, 250_000.0, -750_000.0)
    origin = Garnet::Math::FloatingOrigin.new(far_origin, threshold: 500.0)

    a = Garnet::Math::WorldPosition.new(1_000_000.001, 250_000.0, -750_000.0)
    b = Garnet::Math::WorldPosition.new(1_000_000.002, 250_000.0, -750_000.0)

    # Raw Float32 loses the 1mm difference at 1e6m, whereas relative_to preserves it accurately
    local_a = a.relative_to(origin.origin)
    local_b = b.relative_to(origin.origin)
    (local_b.x - local_a.x).should be_close(0.001_f32, 1e-6_f32)

    # Moving within threshold does not shift
    origin.recenter_if_needed(far_origin + Garnet::Math::Vec3d.new(100.0, 0.0, 0.0)).should be_nil
    origin.shift_count.should eq(0_u64)

    # Crossing threshold shifts origin and returns exact delta
    delta = origin.recenter_if_needed(far_origin + Garnet::Math::Vec3d.new(600.0, 0.0, 0.0))
    delta.should_not be_nil
    if shift = delta
      shift.x.should be_close(600.0, 1e-9)
    end
    origin.shift_count.should eq(1_u64)
    origin.to_local(origin.origin).should eq(Garnet::Math::Vec3.zero)
  end

  it "supports Vec3d, Bounds3d and Mat4d relative conversion" do
    t = Garnet::Math::Mat4d.translation(Garnet::Math::Vec3d.new(100_000.25, 0.0, 0.0))
    s = Garnet::Math::Mat4d.scaling(Garnet::Math::Vec3d.new(2.0, 2.0, 2.0))
    composed = t * s
    pt = composed.transform_point(Garnet::Math::Vec3d.new(1.0, 0.0, 0.0))
    pt.x.should be_close(100_002.25, 1e-9)

    rel_mat = composed.relative_to(Garnet::Math::Vec3d.new(100_000.0, 0.0, 0.0))
    rx, _, _, _ = rel_mat.transform(1_f32, 0_f32, 0_f32, 1_f32)
    rx.should be_close(2.25_f32, 1e-5_f32)

    bounds = Garnet::Math::Bounds3d.new(
      Garnet::Math::Vec3d.new(100_000.0, -10.0, -10.0),
      Garnet::Math::Vec3d.new(100_010.0, 10.0, 10.0)
    )
    bounds.contains?(pt).should be_true
  end
end
