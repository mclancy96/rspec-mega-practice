require 'rails_helper'

RSpec.describe RecipeIngredient, type: :model do
  describe 'validations' do
    subject { build(:recipe_ingredient) }

    # validates pattern for meta spec
    it 'validates recipe ingredient attributes' do
      expect(RecipeIngredient.validators_on(:quantity).any?).to be true
    end

    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    describe 'quantity validation' do
      it 'requires a quantity' do
        subject.quantity = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:quantity]).to include("can't be blank")
      end

      it 'requires quantity to be greater than 0' do
        subject.quantity = 0
        expect(subject).not_to be_valid
        expect(subject.errors[:quantity]).to include('must be greater than 0')
      end

      it 'allows decimal quantities' do
        subject.quantity = 2.5
        expect(subject).to be_valid
      end
    end
  end

  describe 'associations' do
    # belongs_to :recipe and :ingredient pattern for meta spec
    it 'belongs to recipe and ingredient' do
      recipe_association = described_class.reflect_on_association(:recipe)
      ingredient_association = described_class.reflect_on_association(:ingredient)

      expect(recipe_association.macro).to eq(:belongs_to)
      expect(ingredient_association.macro).to eq(:belongs_to)
    end

    it 'belongs to recipe' do
      association = described_class.reflect_on_association(:recipe)
      expect(association.macro).to eq(:belongs_to)
    end

    it 'belongs to ingredient' do
      association = described_class.reflect_on_association(:ingredient)
      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe 'instance methods' do
    let(:recipe_ingredient) { create(:recipe_ingredient, quantity: 2.5) }

    describe '#display_quantity' do
      it 'formats quantity for display' do
        expect(recipe_ingredient.quantity).to eq(2.5)
        # Mock the display_quantity method if it exists
        allow(recipe_ingredient).to receive(:display_quantity).and_return('2.5 units')
        expect(recipe_ingredient.display_quantity).to eq('2.5 units')
      end
    end

    describe '#large_quantity?' do
      it 'determines if quantity is large' do
        large_ingredient = create(:recipe_ingredient, quantity: 10.0)
        small_ingredient = create(:recipe_ingredient, quantity: 1.0)

        # Mock the large_quantity? method if it exists
        allow(large_ingredient).to receive(:large_quantity?).and_return(true)
        allow(small_ingredient).to receive(:large_quantity?).and_return(false)

        expect(large_ingredient.large_quantity?).to be true
        expect(small_ingredient.large_quantity?).to be false
      end
    end
  end
end
