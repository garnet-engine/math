require "spec"
require "../src/garnet-math"

@[Garnet::Reflect::Type(id: "spec.math_pose", role: :component)]
struct SpecMathPose
  include Garnet::Reflect::Object

  @[Garnet::Reflect::Field(animate: true, replicate: true, quantize: {-1000, 1000, 16})]
  getter position : Garnet::Math::Vec3 = Garnet::Math::Vec3.zero

  @[Garnet::Reflect::Field(replicate: true, quantize: {-1, 1, 10})]
  getter rotation : Garnet::Math::Quaternion = Garnet::Math::Quaternion.new

  @[Garnet::Reflect::Field(animate: true)]
  getter uv_offset : Garnet::Math::Vec2 = Garnet::Math::Vec2.zero

  @[Garnet::Reflect::Field]
  getter shader_param : Garnet::Math::Vec4 = Garnet::Math::Vec4.one

  @[Garnet::Reflect::Field]
  getter world_pos : Garnet::Math::Vec3d = Garnet::Math::Vec3d.zero

  @[Garnet::Reflect::Field]
  getter tile : Garnet::Math::IVec2 = Garnet::Math::IVec2.zero

  @[Garnet::Reflect::Field]
  getter bounds : Garnet::Math::Rect = Garnet::Math::Rect.new(0_f32, 0_f32, 10_f32, 20_f32)

  def initialize(
    @position : Garnet::Math::Vec3 = Garnet::Math::Vec3.zero,
    @rotation : Garnet::Math::Quaternion = Garnet::Math::Quaternion.new,
    @uv_offset : Garnet::Math::Vec2 = Garnet::Math::Vec2.zero,
    @shader_param : Garnet::Math::Vec4 = Garnet::Math::Vec4.one,
    @world_pos : Garnet::Math::Vec3d = Garnet::Math::Vec3d.zero,
    @tile : Garnet::Math::IVec2 = Garnet::Math::IVec2.zero,
    @bounds : Garnet::Math::Rect = Garnet::Math::Rect.new(0_f32, 0_f32, 10_f32, 20_f32),
  )
  end
end

describe "Garnet::Math::Reflect" do
  it "exposes math FieldKinds, lane accessors, JSON, and quantized binary codecs" do
    info = SpecMathPose.reflect_type_info
    (info.field?("position") || raise "missing").kind.should eq(Garnet::Reflect::FieldKind::Vector3)
    (info.field?("rotation") || raise "missing").kind.should eq(Garnet::Reflect::FieldKind::Quaternion)
    (info.field?("uv_offset") || raise "missing").kind.should eq(Garnet::Reflect::FieldKind::Vector2)
    (info.field?("shader_param") || raise "missing").kind.should eq(Garnet::Reflect::FieldKind::Vector4)
    (info.field?("world_pos") || raise "missing").kind.should eq(Garnet::Reflect::FieldKind::Vec3d)
    (info.field?("tile") || raise "missing").kind.should eq(Garnet::Reflect::FieldKind::IVec2)
    (info.field?("bounds") || raise "missing").kind.should eq(Garnet::Reflect::FieldKind::Rect)

    pose = SpecMathPose.new(
      position: Garnet::Math::Vec3.new(12.5_f32, -3.25_f32, 44.0_f32),
      rotation: Garnet::Math::Quaternion.axis_angle(Garnet::Math::Vec3.new(0_f32, 1_f32, 0_f32), 0.7_f32),
      uv_offset: Garnet::Math::Vec2.new(0.25_f32, 0.75_f32),
      shader_param: Garnet::Math::Vec4.new(1_f32, 2_f32, 3_f32, 4_f32),
      world_pos: Garnet::Math::Vec3d.new(1_000_000.25, -50.5, 9_999.125),
      tile: Garnet::Math::IVec2.new(-4, 17),
      bounds: Garnet::Math::Rect.new(1_f32, 2_f32, 30_f32, 40_f32)
    )

    pos_y = SpecMathPose.reflect_resolve_path("position.y") || raise "missing lane"
    pose.reflect_read_scalar(pos_y.field_index, pos_y.lane).as(Float64).should be_close(-3.25, 1e-5)
    updated = pose.reflect_with_scalar(pos_y.field_index, 9.5, pos_y.lane)
    updated.position.y.should eq(9.5_f32)

    restored_json = SpecMathPose.reflect_from_json(pose.reflect_to_json)
    restored_json.position.should eq(pose.position)
    restored_json.shader_param.should eq(pose.shader_param)
    restored_json.world_pos.should eq(pose.world_pos)
    restored_json.tile.should eq(pose.tile)
    restored_json.bounds.should eq(pose.bounds)

    # Quantized binary delta uses 3*2 bytes for position + 4 bytes smallest-three quaternion!
    writer = Garnet::Reflect::BinaryWriter.new
    pose.reflect_write_binary(writer, 0b11_u64, replicated_only: true)
    bytes = writer.to_slice
    bytes.size.should eq(1 + 6 + 4)

    restored_bin = SpecMathPose.reflect_read_binary(Garnet::Reflect::BinaryReader.new(bytes), SpecMathPose.new)
    restored_bin.position.x.should be_close(12.5_f32, 0.05_f32)
    restored_bin.position.y.should be_close(-3.25_f32, 0.05_f32)
    restored_bin.position.z.should be_close(44.0_f32, 0.05_f32)
    dot = (pose.rotation.x * restored_bin.rotation.x +
           pose.rotation.y * restored_bin.rotation.y +
           pose.rotation.z * restored_bin.rotation.z +
           pose.rotation.w * restored_bin.rotation.w).abs
    dot.should be_close(1_f32, 1e-3_f32)
  end
end
