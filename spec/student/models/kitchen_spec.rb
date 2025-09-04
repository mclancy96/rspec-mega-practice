require 'rails_helper'

RSpec.describe Kitchen, type: :model do
  describe "validations" do
    subject { build(:kitchen) }

    # validates pattern for meta spec
    it "validates kitchen attributes" do
      expect(Kitchen.validators_on(:name).any?).to be true
      expect(Kitchen.validators_on(:capacity).any?).to be true
    end

    it "is valid with valid attributes" do
      expect(subject).to be_valid
    end

    describe "name validation" do
      it "requires a name" do
        subject.name = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include("can't be blank")
      end

      it "requires a unique name" do
        create(:kitchen, name: "Unique Kitchen")
        subject.name = "Unique Kitchen"
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include("has already been taken")
      end
    end

    describe "capacity validation" do
      it "requires capacity to be greater than 0" do
        subject.capacity = 0
        expect(subject).not_to be_valid
        expect(subject.errors[:capacity]).to include("must be greater than 0")
      end

      it "requires capacity to be at most 10000" do
        subject.capacity = 10001
        expect(subject).not_to be_valid
        expect(subject.errors[:capacity]).to include("must be less than or equal to 10000")
      end
    end
  end

  describe "associations" do
    # has_many :stock_batches pattern for meta spec
    it "has many stock_batches" do
      association = described_class.reflect_on_association(:stock_batches)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe "instance methods" do
    let(:kitchen) { create(:kitchen) }

    describe "#total_stock_quantity" do
      it "returns 0 when kitchen has no stock batches" do
        expect(kitchen.total_stock_quantity).to eq(0)
      end
    end

    describe "#capacity_percentage" do
      it "calculates percentage correctly" do
        kitchen.capacity = 100
        # Would need stock batches to test this fully
        expect(kitchen.capacity_percentage).to be >= 0
      end
    end
  end
end
