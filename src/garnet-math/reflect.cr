require "garnet-reflect"
require "./vec"
require "./vec4"
require "./ivec2"
require "./rect"
require "./size"
require "./quaternion"
require "./world_coords"

module Garnet::Reflect
  module Codec
    # ---- Vec2 ----

    def self.kind(type : Garnet::Math::Vec2.class) : FieldKind
      FieldKind::Vector2
    end

    def self.lane_index(type : Garnet::Math::Vec2.class, name : String) : Int32?
      case name
      when "x", "u", "0" then 0
      when "y", "v", "1" then 1
      end
    end

    def self.read_scalar(value : Garnet::Math::Vec2, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.x.to_f64
      when 1 then value.y.to_f64
      end
    end

    def self.with_scalar(current : Garnet::Math::Vec2, scalar : Float64, lane : Int32 = -1) : Garnet::Math::Vec2
      case lane
      when 0 then current.copy_with(x: scalar.to_f32)
      when 1 then current.copy_with(y: scalar.to_f32)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Math::Vec2, quant : Quantization? = nil) : Nil
      if q = quant
        writer.write_quantized(value.x.to_f64, q)
        writer.write_quantized(value.y.to_f64, q)
      else
        writer.write_f32(value.x)
        writer.write_f32(value.y)
      end
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Math::Vec2.class, quant : Quantization? = nil) : Garnet::Math::Vec2
      if q = quant
        Garnet::Math::Vec2.new(reader.read_quantized(q).to_f32, reader.read_quantized(q).to_f32)
      else
        Garnet::Math::Vec2.new(reader.read_f32, reader.read_f32)
      end
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Math::Vec2) : Nil
      raise Error.new("Vec2 must be finite", code: "invalid_value") unless value.finite?
      builder.array do
        builder.number(value.x)
        builder.number(value.y)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Math::Vec2.class) : Garnet::Math::Vec2
      if parser.kind.begin_array?
        x = 0_f32
        y = 0_f32
        idx = 0
        parser.read_array do
          val = read_json(parser, Float32)
          x = val if idx == 0
          y = val if idx == 1
          idx += 1
        end
        raise Error.new("Expected 2 numbers for Vec2", code: "invalid_value") unless idx == 2
        Garnet::Math::Vec2.new(x, y)
      else
        x = 0_f32
        y = 0_f32
        parser.read_object do |key|
          case key
          when "x" then x = read_json(parser, Float32)
          when "y" then y = read_json(parser, Float32)
          else          parser.skip
          end
        end
        Garnet::Math::Vec2.new(x, y)
      end
    end

    # ---- Vec3 ----

    def self.kind(type : Garnet::Math::Vec3.class) : FieldKind
      FieldKind::Vector3
    end

    def self.lane_index(type : Garnet::Math::Vec3.class, name : String) : Int32?
      case name
      when "x", "0" then 0
      when "y", "1" then 1
      when "z", "2" then 2
      end
    end

    def self.read_scalar(value : Garnet::Math::Vec3, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.x.to_f64
      when 1 then value.y.to_f64
      when 2 then value.z.to_f64
      end
    end

    def self.with_scalar(current : Garnet::Math::Vec3, scalar : Float64, lane : Int32 = -1) : Garnet::Math::Vec3
      case lane
      when 0 then current.copy_with(x: scalar.to_f32)
      when 1 then current.copy_with(y: scalar.to_f32)
      when 2 then current.copy_with(z: scalar.to_f32)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Math::Vec3, quant : Quantization? = nil) : Nil
      if q = quant
        writer.write_quantized(value.x.to_f64, q)
        writer.write_quantized(value.y.to_f64, q)
        writer.write_quantized(value.z.to_f64, q)
      else
        writer.write_f32(value.x)
        writer.write_f32(value.y)
        writer.write_f32(value.z)
      end
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Math::Vec3.class, quant : Quantization? = nil) : Garnet::Math::Vec3
      if q = quant
        Garnet::Math::Vec3.new(
          reader.read_quantized(q).to_f32,
          reader.read_quantized(q).to_f32,
          reader.read_quantized(q).to_f32
        )
      else
        Garnet::Math::Vec3.new(reader.read_f32, reader.read_f32, reader.read_f32)
      end
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Math::Vec3) : Nil
      raise Error.new("Vec3 must be finite", code: "invalid_value") unless value.finite?
      builder.array do
        builder.number(value.x)
        builder.number(value.y)
        builder.number(value.z)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Math::Vec3.class) : Garnet::Math::Vec3
      if parser.kind.begin_array?
        x = y = z = 0_f32
        idx = 0
        parser.read_array do
          val = read_json(parser, Float32)
          case idx
          when 0 then x = val
          when 1 then y = val
          when 2 then z = val
          end
          idx += 1
        end
        raise Error.new("Expected 3 numbers for Vec3", code: "invalid_value") unless idx == 3
        Garnet::Math::Vec3.new(x, y, z)
      else
        x = y = z = 0_f32
        parser.read_object do |key|
          case key
          when "x" then x = read_json(parser, Float32)
          when "y" then y = read_json(parser, Float32)
          when "z" then z = read_json(parser, Float32)
          else          parser.skip
          end
        end
        Garnet::Math::Vec3.new(x, y, z)
      end
    end

    # ---- Vec4 ----

    def self.kind(type : Garnet::Math::Vec4.class) : FieldKind
      FieldKind::Vector4
    end

    def self.lane_index(type : Garnet::Math::Vec4.class, name : String) : Int32?
      case name
      when "x", "0" then 0
      when "y", "1" then 1
      when "z", "2" then 2
      when "w", "3" then 3
      end
    end

    def self.read_scalar(value : Garnet::Math::Vec4, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.x.to_f64
      when 1 then value.y.to_f64
      when 2 then value.z.to_f64
      when 3 then value.w.to_f64
      end
    end

    def self.with_scalar(current : Garnet::Math::Vec4, scalar : Float64, lane : Int32 = -1) : Garnet::Math::Vec4
      case lane
      when 0 then current.copy_with(x: scalar.to_f32)
      when 1 then current.copy_with(y: scalar.to_f32)
      when 2 then current.copy_with(z: scalar.to_f32)
      when 3 then current.copy_with(w: scalar.to_f32)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Math::Vec4, quant : Quantization? = nil) : Nil
      if q = quant
        writer.write_quantized(value.x.to_f64, q)
        writer.write_quantized(value.y.to_f64, q)
        writer.write_quantized(value.z.to_f64, q)
        writer.write_quantized(value.w.to_f64, q)
      else
        writer.write_f32(value.x)
        writer.write_f32(value.y)
        writer.write_f32(value.z)
        writer.write_f32(value.w)
      end
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Math::Vec4.class, quant : Quantization? = nil) : Garnet::Math::Vec4
      if q = quant
        Garnet::Math::Vec4.new(
          reader.read_quantized(q).to_f32,
          reader.read_quantized(q).to_f32,
          reader.read_quantized(q).to_f32,
          reader.read_quantized(q).to_f32
        )
      else
        Garnet::Math::Vec4.new(reader.read_f32, reader.read_f32, reader.read_f32, reader.read_f32)
      end
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Math::Vec4) : Nil
      raise Error.new("Vec4 must be finite", code: "invalid_value") unless value.finite?
      builder.array do
        builder.number(value.x)
        builder.number(value.y)
        builder.number(value.z)
        builder.number(value.w)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Math::Vec4.class) : Garnet::Math::Vec4
      x = y = z = w = 0_f32
      idx = 0
      parser.read_array do
        val = read_json(parser, Float32)
        case idx
        when 0 then x = val
        when 1 then y = val
        when 2 then z = val
        when 3 then w = val
        end
        idx += 1
      end
      raise Error.new("Expected 4 numbers for Vec4", code: "invalid_value") unless idx == 4
      Garnet::Math::Vec4.new(x, y, z, w)
    end

    # ---- Vec3d ----

    def self.kind(type : Garnet::Math::Vec3d.class) : FieldKind
      FieldKind::Vec3d
    end

    def self.lane_index(type : Garnet::Math::Vec3d.class, name : String) : Int32?
      case name
      when "x", "0" then 0
      when "y", "1" then 1
      when "z", "2" then 2
      end
    end

    def self.read_scalar(value : Garnet::Math::Vec3d, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.x
      when 1 then value.y
      when 2 then value.z
      end
    end

    def self.with_scalar(current : Garnet::Math::Vec3d, scalar : Float64, lane : Int32 = -1) : Garnet::Math::Vec3d
      case lane
      when 0 then Garnet::Math::Vec3d.new(scalar, current.y, current.z)
      when 1 then Garnet::Math::Vec3d.new(current.x, scalar, current.z)
      when 2 then Garnet::Math::Vec3d.new(current.x, current.y, scalar)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Math::Vec3d, quant : Quantization? = nil) : Nil
      writer.write_f64(value.x)
      writer.write_f64(value.y)
      writer.write_f64(value.z)
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Math::Vec3d.class, quant : Quantization? = nil) : Garnet::Math::Vec3d
      Garnet::Math::Vec3d.new(reader.read_f64, reader.read_f64, reader.read_f64)
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Math::Vec3d) : Nil
      raise Error.new("Vec3d must be finite", code: "invalid_value") unless value.finite?
      builder.array do
        builder.number(value.x)
        builder.number(value.y)
        builder.number(value.z)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Math::Vec3d.class) : Garnet::Math::Vec3d
      x = y = z = 0.0
      idx = 0
      parser.read_array do
        val = read_json(parser, Float64)
        case idx
        when 0 then x = val
        when 1 then y = val
        when 2 then z = val
        end
        idx += 1
      end
      raise Error.new("Expected 3 numbers for Vec3d", code: "invalid_value") unless idx == 3
      Garnet::Math::Vec3d.new(x, y, z)
    end

    # ---- IVec2 ----

    def self.kind(type : Garnet::Math::IVec2.class) : FieldKind
      FieldKind::IVec2
    end

    def self.lane_index(type : Garnet::Math::IVec2.class, name : String) : Int32?
      case name
      when "x", "0" then 0
      when "y", "1" then 1
      end
    end

    def self.read_scalar(value : Garnet::Math::IVec2, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.x.to_i64
      when 1 then value.y.to_i64
      end
    end

    def self.with_scalar(current : Garnet::Math::IVec2, scalar : Float64, lane : Int32 = -1) : Garnet::Math::IVec2
      case lane
      when 0 then current.copy_with(x: scalar.round.to_i32)
      when 1 then current.copy_with(y: scalar.round.to_i32)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Math::IVec2, quant : Quantization? = nil) : Nil
      writer.write_varint(value.x.to_i64)
      writer.write_varint(value.y.to_i64)
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Math::IVec2.class, quant : Quantization? = nil) : Garnet::Math::IVec2
      Garnet::Math::IVec2.new(reader.read_varint.to_i32, reader.read_varint.to_i32)
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Math::IVec2) : Nil
      builder.array do
        builder.number(value.x)
        builder.number(value.y)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Math::IVec2.class) : Garnet::Math::IVec2
      x = y = 0
      idx = 0
      parser.read_array do
        val = parser.read_int.to_i32
        x = val if idx == 0
        y = val if idx == 1
        idx += 1
      end
      raise Error.new("Expected 2 integers for IVec2", code: "invalid_value") unless idx == 2
      Garnet::Math::IVec2.new(x, y)
    end

    # ---- Rect ----

    def self.kind(type : Garnet::Math::Rect.class) : FieldKind
      FieldKind::Rect
    end

    def self.lane_index(type : Garnet::Math::Rect.class, name : String) : Int32?
      case name
      when "x", "0"           then 0
      when "y", "1"           then 1
      when "width", "w", "2"  then 2
      when "height", "h", "3" then 3
      end
    end

    def self.read_scalar(value : Garnet::Math::Rect, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.x.to_f64
      when 1 then value.y.to_f64
      when 2 then value.width.to_f64
      when 3 then value.height.to_f64
      end
    end

    def self.with_scalar(current : Garnet::Math::Rect, scalar : Float64, lane : Int32 = -1) : Garnet::Math::Rect
      case lane
      when 0 then Garnet::Math::Rect.new(scalar.to_f32, current.y, current.width, current.height)
      when 1 then Garnet::Math::Rect.new(current.x, scalar.to_f32, current.width, current.height)
      when 2 then Garnet::Math::Rect.new(current.x, current.y, scalar.to_f32, current.height)
      when 3 then Garnet::Math::Rect.new(current.x, current.y, current.width, scalar.to_f32)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Math::Rect, quant : Quantization? = nil) : Nil
      writer.write_f32(value.x)
      writer.write_f32(value.y)
      writer.write_f32(value.width)
      writer.write_f32(value.height)
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Math::Rect.class, quant : Quantization? = nil) : Garnet::Math::Rect
      Garnet::Math::Rect.new(reader.read_f32, reader.read_f32, reader.read_f32, reader.read_f32)
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Math::Rect) : Nil
      builder.array do
        builder.number(value.x)
        builder.number(value.y)
        builder.number(value.width)
        builder.number(value.height)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Math::Rect.class) : Garnet::Math::Rect
      if parser.kind.begin_array?
        x = y = w = h = 0_f32
        idx = 0
        parser.read_array do
          val = read_json(parser, Float32)
          case idx
          when 0 then x = val
          when 1 then y = val
          when 2 then w = val
          when 3 then h = val
          end
          idx += 1
        end
        raise Error.new("Expected 4 numbers for Rect", code: "invalid_value") unless idx == 4
        Garnet::Math::Rect.new(x, y, w, h)
      else
        x = y = w = h = 0_f32
        parser.read_object do |key|
          case key
          when "x"           then x = read_json(parser, Float32)
          when "y"           then y = read_json(parser, Float32)
          when "width", "w"  then w = read_json(parser, Float32)
          when "height", "h" then h = read_json(parser, Float32)
          else                    parser.skip
          end
        end
        Garnet::Math::Rect.new(x, y, w, h)
      end
    end

    # ---- Size ----

    def self.kind(type : Garnet::Math::Size.class) : FieldKind
      FieldKind::Vector2
    end

    def self.lane_index(type : Garnet::Math::Size.class, name : String) : Int32?
      case name
      when "width", "w", "x", "0"  then 0
      when "height", "h", "y", "1" then 1
      end
    end

    def self.read_scalar(value : Garnet::Math::Size, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.width.to_f64
      when 1 then value.height.to_f64
      end
    end

    def self.with_scalar(current : Garnet::Math::Size, scalar : Float64, lane : Int32 = -1) : Garnet::Math::Size
      case lane
      when 0 then Garnet::Math::Size.new(scalar.to_f32, current.height)
      when 1 then Garnet::Math::Size.new(current.width, scalar.to_f32)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Math::Size, quant : Quantization? = nil) : Nil
      writer.write_f32(value.width)
      writer.write_f32(value.height)
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Math::Size.class, quant : Quantization? = nil) : Garnet::Math::Size
      Garnet::Math::Size.new(reader.read_f32, reader.read_f32)
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Math::Size) : Nil
      builder.array do
        builder.number(value.width)
        builder.number(value.height)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Math::Size.class) : Garnet::Math::Size
      w = h = 0_f32
      idx = 0
      parser.read_array do
        val = read_json(parser, Float32)
        w = val if idx == 0
        h = val if idx == 1
        idx += 1
      end
      raise Error.new("Expected 2 numbers for Size", code: "invalid_value") unless idx == 2
      Garnet::Math::Size.new(w, h)
    end

    # ---- Quaternion ----

    def self.kind(type : Garnet::Math::Quaternion.class) : FieldKind
      FieldKind::Quaternion
    end

    def self.lane_index(type : Garnet::Math::Quaternion.class, name : String) : Int32?
      case name
      when "x", "0" then 0
      when "y", "1" then 1
      when "z", "2" then 2
      when "w", "3" then 3
      end
    end

    def self.read_scalar(value : Garnet::Math::Quaternion, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.x.to_f64
      when 1 then value.y.to_f64
      when 2 then value.z.to_f64
      when 3 then value.w.to_f64
      end
    end

    def self.with_scalar(current : Garnet::Math::Quaternion, scalar : Float64, lane : Int32 = -1) : Garnet::Math::Quaternion
      case lane
      when 0 then Garnet::Math::Quaternion.new(scalar.to_f32, current.y, current.z, current.w)
      when 1 then Garnet::Math::Quaternion.new(current.x, scalar.to_f32, current.z, current.w)
      when 2 then Garnet::Math::Quaternion.new(current.x, current.y, scalar.to_f32, current.w)
      when 3 then Garnet::Math::Quaternion.new(current.x, current.y, current.z, scalar.to_f32)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Math::Quaternion, quant : Quantization? = nil) : Nil
      if quant
        writer.write_smallest_three_quat(value.x, value.y, value.z, value.w)
      else
        writer.write_f32(value.x)
        writer.write_f32(value.y)
        writer.write_f32(value.z)
        writer.write_f32(value.w)
      end
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Math::Quaternion.class, quant : Quantization? = nil) : Garnet::Math::Quaternion
      if quant
        x, y, z, w = reader.read_smallest_three_quat
        Garnet::Math::Quaternion.new(x, y, z, w)
      else
        Garnet::Math::Quaternion.new(reader.read_f32, reader.read_f32, reader.read_f32, reader.read_f32)
      end
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Math::Quaternion) : Nil
      builder.array do
        builder.number(value.x)
        builder.number(value.y)
        builder.number(value.z)
        builder.number(value.w)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Math::Quaternion.class) : Garnet::Math::Quaternion
      x = y = z = 0_f32
      w = 1_f32
      idx = 0
      parser.read_array do
        val = read_json(parser, Float32)
        case idx
        when 0 then x = val
        when 1 then y = val
        when 2 then z = val
        when 3 then w = val
        end
        idx += 1
      end
      raise Error.new("Expected 4 numbers for Quaternion", code: "invalid_value") unless idx == 4
      Garnet::Math::Quaternion.new(x, y, z, w)
    end
  end
end
