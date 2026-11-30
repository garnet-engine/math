require "spec"
require "../src/garnet-math/vec"

include Garnet::Math

describe Vec2 do
  describe "#+(other : Vector)" do
    it "adds" do
      point = Vec2.new(100f32, 200f32)
      vector = Vec2.new(10f32, 20f32)

      res = point + vector
      res.should be_a(Vec2)
      res.x.should eq(110)
      res.y.should eq(220)
    end
  end

  describe "#+(other : Size)" do
    it "adds" do
      point = Vec2.new(100f32, 200f32)
      size = Size.new(10f32, 20f32)

      res = point + size
      res.should be_a(Vec2)
      res.x.should eq(110)
      res.y.should eq(220)
    end
  end

  describe "#-(other : self)" do
    it "subtracts" do
      point = Vec2.new(100f32, 200f32)
      other_point = Vec2.new(10f32, 20f32)

      res = point - other_point
      res.should be_a(Vec2)
      res.x.should eq(90)
      res.y.should eq(180)
    end
  end

  describe "#-(other : Vector)" do
    it "subtracts" do
      point = Vec2.new(100f32, 200f32)
      vector = Vec2.new(10f32, 20f32)

      res = point - vector
      res.should be_a(Vec2)
      res.x.should eq(90)
      res.y.should eq(180)
    end
  end

  describe "#-(other : Size)" do
    it "subtracts" do
      point = Vec2.new(100f32, 200f32)
      size = Size.new(10f32, 20f32)

      res = point - size
      res.should be_a(Vec2)
      res.x.should eq(90)
      res.y.should eq(180)
    end
  end

  describe "#-" do
    it "negates" do
      point = Vec2.new(100f32, 200f32)

      res = -point
      res.should be_a(Vec2)
      res.x.should eq(-100)
      res.y.should eq(-200)
    end
  end

  describe "#==(other : self)" do
    it "compares" do
      point = Vec2.new(100f32, 200f32)
      same = Vec2.new(100f32, 200f32)
      different = Vec2.new(1f32, 2f32)

      (point == same).should eq(true)
      (point != same).should eq(false)
      (point == different).should eq(false)
      (point != different).should eq(true)
    end
  end

  describe "#inspect(io)" do
    it "inspects" do
      vector = Vec2.new(100f32, 200f32)
      vector.inspect.should eq("Garnet::Math::Vec2(x: 100.0, y: 200.0)")
    end
  end
end
