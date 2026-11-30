require "spec"
require "../src/garnet-math/vec"

include Garnet::Math

describe Vec2 do
  describe "#+(other : self)" do
    it "adds" do
      vector = Vec2.new(100f32, 200f32)
      other_vector = Vec2.new(10f32, 20f32)

      res = vector + other_vector
      res.should be_a(Vec2)
      res.x.should eq(110)
      res.y.should eq(220)
    end
  end

  describe "#-(other : self)" do
    it "subtracts" do
      vector = Vec2.new(100f32, 200f32)
      other_vector = Vec2.new(10f32, 20f32)

      res = vector - other_vector
      res.should be_a(Vec2)
      res.x.should eq(90)
      res.y.should eq(180)
    end
  end

  describe "#-" do
    it "negates" do
      vector = Vec2.new(100f32, 200f32)

      res = -vector
      res.should be_a(Vec2)
      res.x.should eq(-100)
      res.y.should eq(-200)
    end
  end

  describe "#*(other : Float32)" do
    it "multiplies" do
      vector = Vec2.new(100f32, 200f32)

      res = vector * 0.1
      res.should be_a(Vec2)
      res.x.should eq(10)
      res.y.should eq(20)
    end
  end

  describe "#/(other : Float32)" do
    it "divides" do
      vector = Vec2.new(100f32, 200f32)

      res = vector / 10
      res.should be_a(Vec2)
      res.x.should eq(10)
      res.y.should eq(20)
    end
  end

  describe "#==(other : self)" do
    it "compares" do
      vector = Vec2.new(100f32, 200f32)
      same = Vec2.new(100f32, 200f32)
      different = Vec2.new(1f32, 2f32)

      (vector == same).should eq(true)
      (vector != same).should eq(false)
      (vector == different).should eq(false)
      (vector != different).should eq(true)
    end
  end

  describe "#inspect(io)" do
    it "inspects" do
      vector = Vec2.new(100f32, 200f32)
      vector.inspect.should eq("Garnet::Math::Vec2(x: 100.0, y: 200.0)")
    end
  end
end
