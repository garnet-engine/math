require "spec"
require "../src/garnet-math"

include Garnet::Math

def is_identity(matrix)
  0.upto(15) do |i|
    matrix[i].should eq(i % 5 != 0 ? 0 : 1)
  end
end

def is_ones(matrix)
  0.upto(15) do |i|
    matrix[i].should eq(1)
  end
end

describe Mat4 do
  context "mutations" do
    describe "#translate!" do
      it "should translate in-place" do
        matrix = Mat4.one
        matrix.translate!(2, 4)

        0.upto(15) do |i|
          row = i % 4
          column = (i / 4).to_i
          matrix[row, column].should eq(column == 3 ? 7 : 1)
        end
      end
    end

    describe "#scale!" do
      it "should scale in-place" do
        matrix = Mat4.one
        matrix.scale!(2, 4)

        0.upto(3) do |i|
          matrix[i].should eq(2)
        end
        4.upto(7) do |i|
          matrix[i].should eq(4)
        end
        8.upto(15) do |i|
          matrix[i].should eq(1)
        end
      end
    end

    describe "#rotate_z!" do
      it "should rotate in-place" do
        matrix = Mat4.one
        matrix.rotate_z!(2)

        0.upto(3) do |i|
          matrix[i].should be_close(0.493f32, 0.001)
        end
        4.upto(7) do |i|
          matrix[i].should be_close(-1.325f32, 0.001)
        end
        8.upto(15) do |i|
          matrix[i].should eq(1)
        end
      end
    end
  end

  context "immutable" do
    describe "#transform(x, y)" do
      it "should transform" do
        matrix = Mat4.one
        transform = matrix.transform(1, 1)
        transform[0].should eq(3)
        transform[1].should eq(3)
      end
    end

    describe "#*(other)" do
      it "performs matrix multiplication" do
        ones = Mat4.one
        matrix = (ones * ones)

        0.upto(15) do |i|
          matrix[i].should eq(4)
        end
      end
    end

    describe "#translate" do
      it "should translate immutably" do
        matrix = Mat4.one
        translated = matrix.translate(2, 4)

        is_ones(matrix)

        0.upto(15) do |i|
          row = i % 4
          column = (i / 4).to_i
          translated[row, column].should eq(column == 3 ? 7 : 1)
        end
      end
    end

    describe "#scale" do
      it "should scale immutably" do
        matrix = Mat4.one
        scaled = matrix.scale(2, 4)

        is_ones(matrix)

        0.upto(3) do |i|
          scaled[i].should eq(2)
        end
        4.upto(7) do |i|
          scaled[i].should eq(4)
        end
        8.upto(15) do |i|
          scaled[i].should eq(1)
        end
      end
    end

    describe "#rotate_z!" do
      it "should rotate in-place" do
        matrix = Mat4.one
        rotated = matrix.rotate_z(2)

        is_ones(matrix)

        0.upto(3) do |i|
          rotated[i].should be_close(0.493f32, 0.001)
        end
        4.upto(7) do |i|
          rotated[i].should be_close(-1.325f32, 0.001)
        end
        8.upto(15) do |i|
          rotated[i].should eq(1)
        end
      end
    end
  end
end

describe "Mat4#inverse?" do
  it "inverts projections and rejects singular matrices" do
    camera = Mat4.perspective(1.1_f32, 1.6_f32, 0.3_f32, 320_f32) * Mat4.look_at(Vec3.new(1, 2, 3), Vec3.new(0, 0, -5))
    inverse = camera.inverse?.not_nil!
    product = camera * inverse
    16.times { |i| product[i].should be_close(i % 5 == 0 ? 1 : 0, 1e-3) }
    x, y, z, w = inverse.transform(0_f32, 0_f32, 0.5_f32, 1_f32)
    a, b, c, d = camera.transform(x / w, y / w, z / w, 1_f32)
    (c / d).should be_close(0.5, 1e-4)
    Mat4.new(StaticArray(Float32, 16).new(0_f32)).inverse?.should be_nil
  end
end
