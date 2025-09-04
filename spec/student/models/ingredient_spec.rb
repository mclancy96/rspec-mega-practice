require 'rails_helper'

RSpec.describe Ingredient, type: :model do
  describe 'validations' do
    subject { build(:ingredient) }

    # validates pattern for meta spec
    it 'validates ingredient attributes' do
      expect(Ingredient.validators_on(:name).any?).to be true
      expect(Ingredient.validators_on(:category).any?).to be true
    end

    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    describe 'name validation' do
      it 'requires a name' do
        subject.name = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include("can't be blank")
      end

      it 'requires a unique name' do
        create(:ingredient, name: 'Unique Ingredient')
        subject.name = 'Unique Ingredient'
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('has already been taken')
      end

      it 'requires name to be at least 2 characters' do
        subject.name = 'A'
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('is too short (minimum is 2 characters)')
      end
    end

    describe 'category validation' do
      it 'requires a category' do
        subject.category = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:category]).to include("can't be blank")
      end

      it 'only allows valid categories' do
        valid_categories = %w[meat vegetable herb spice seasoning bone liquid]
        valid_categories.each do |category|
          subject.category = category
          expect(subject).to be_valid
        end
      end

      it 'rejects invalid categories' do
        subject.category = 'invalid'
        expect(subject).not_to be_valid
        expect(subject.errors[:category]).to include('is not included in the list')
      end
    end

    describe 'unit validation' do
      it 'requires a unit' do
        subject.unit = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:unit]).to include("can't be blank")
      end

      it 'only allows valid units' do
        valid_units = %w[grams ounces pounds cups tablespoons teaspoons pieces]
        valid_units.each do |unit|
          subject.unit = unit
          expect(subject).to be_valid
        end
      end
    end
  end

  describe 'associations' do
    # has_many :recipes pattern for meta spec
    it 'has many recipes through recipe_ingredients' do
      association = described_class.reflect_on_association(:recipes)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:through]).to eq(:recipe_ingredients)
    end

    it 'has many recipe_ingredients' do
      association = described_class.reflect_on_association(:recipe_ingredients)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe 'instance methods' do
    let(:ingredient) { create(:ingredient) }

    describe '#recipe_count' do
      it 'returns 0 when ingredient has no recipes' do
        expect(ingredient.recipe_count).to eq(0)
      end

      it 'returns the correct count when ingredient has recipes' do
        recipe1 = create(:recipe)
        recipe2 = create(:recipe)

        # Create RecipeIngredient records with quantity
        create(:recipe_ingredient, recipe: recipe1, ingredient: ingredient)
        create(:recipe_ingredient, recipe: recipe2, ingredient: ingredient)

        expect(ingredient.recipe_count).to eq(2)
      end
    end

    describe '#popular?' do
      it 'returns false when recipe count is 5 or less' do
        5.times do |_|
          recipe = create(:recipe)
          create(:recipe_ingredient, recipe: recipe, ingredient: ingredient)
        end
        expect(ingredient.popular?).to be_falsy
      end

      it 'returns true when recipe count is more than 5' do
        7.times do |_|
          recipe = create(:recipe)
          create(:recipe_ingredient, recipe: recipe, ingredient: ingredient)
        end
        expect(ingredient.popular?).to be_truthy
      end
    end
  end

  describe 'class methods' do
    describe '.by_category' do
      before do
        @vegetable = create(:ingredient, category: 'vegetable', name: 'Carrot')
        @meat = create(:ingredient, category: 'meat', name: 'Chicken')
        @spice = create(:ingredient, category: 'spice', name: 'Salt')
      end

      it 'returns ingredients of the specified category' do
        vegetables = Ingredient.by_category('vegetable')
        expect(vegetables).to include(@vegetable)
        expect(vegetables).not_to include(@meat, @spice)
      end

      it 'returns an ActiveRecord relation' do
        expect(Ingredient.by_category('vegetable')).to be_a(ActiveRecord::Relation)
      end
    end
  end
end
