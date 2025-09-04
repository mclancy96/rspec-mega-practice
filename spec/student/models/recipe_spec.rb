require 'rails_helper'

RSpec.describe Recipe, type: :model do
  describe 'validations' do
    subject { build(:recipe) }

    # validates :name, presence: true
    it 'validates name presence' do
      subject.name = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:name]).to include("can't be blank")
    end

    # validates :instructions, presence: true
    it 'validates instructions presence' do
      subject.instructions = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:instructions]).to include("can't be blank")
    end

    # validates :prep_time, presence: true
    it 'validates prep_time presence' do
      subject.prep_time = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:prep_time]).to include("can't be blank")
    end

    # validates :cook_time, presence: true (if this validation exists)
    it 'validates cook_time presence' do
      subject.cook_time = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:cook_time]).to include("can't be blank")
    end

    # validates :difficulty, presence: true
    it 'validates difficulty presence' do
      subject.difficulty = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:difficulty]).to include("can't be blank")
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

      it 'requires name to be at least 5 characters' do
        subject.name = 'Soup'
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('is too short (minimum is 5 characters)')
      end

      it 'requires name to be at most 100 characters' do
        subject.name = 'A' * 101
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('is too long (maximum is 100 characters)')
      end
    end

    describe 'instructions validation' do
      it 'requires instructions' do
        subject.instructions = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:instructions]).to include("can't be blank")
      end

      it 'requires instructions to be at least 20 characters' do
        subject.instructions = 'Too short'
        expect(subject).not_to be_valid
        expect(subject.errors[:instructions]).to include('is too short (minimum is 20 characters)')
      end
    end

    describe 'prep_time validation' do
      it 'requires prep_time' do
        subject.prep_time = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:prep_time]).to include("can't be blank")
      end

      it 'requires prep_time to be greater than 0' do
        subject.prep_time = 0
        expect(subject).not_to be_valid
        expect(subject.errors[:prep_time]).to include('must be greater than 0')
      end

      it 'requires prep_time to be less than 1440 minutes' do
        subject.prep_time = 1440
        expect(subject).not_to be_valid
        expect(subject.errors[:prep_time]).to include('must be less than 1440')
      end
    end

    describe 'difficulty validation' do
      it 'requires a difficulty' do
        subject.difficulty = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:difficulty]).to include("can't be blank")
      end

      it 'only allows valid difficulties' do
        valid_difficulties = %w[easy medium hard expert]
        valid_difficulties.each do |difficulty|
          subject.difficulty = difficulty
          expect(subject).to be_valid
        end
      end

      it 'rejects invalid difficulties' do
        invalid_difficulties = %w[beginner impossible super_hard]
        invalid_difficulties.each do |difficulty|
          subject.difficulty = difficulty
          expect(subject).not_to be_valid
          expect(subject.errors[:difficulty]).to include('is not included in the list')
        end
      end
    end
  end

  describe 'associations' do
    # belongs_to :stock
    it 'belongs to stock' do
      association = described_class.reflect_on_association(:stock)
      expect(association.macro).to eq(:belongs_to)
    end

    # has_many :recipe_ingredients
    it 'has many recipe_ingredients' do
      association = described_class.reflect_on_association(:recipe_ingredients)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    # has_many :ingredients, through: :recipe_ingredients
    it 'has many ingredients through recipe_ingredients' do
      association = described_class.reflect_on_association(:ingredients)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:through]).to eq(:recipe_ingredients)
    end
  end

  describe 'instance methods' do
    let(:recipe) { create(:recipe, prep_time: 30, cook_time: 60) }

    describe '#total_time' do
      it 'returns the sum of prep_time and cook_time' do
        expect(recipe.total_time).to eq(90)
        expect(recipe.total_time).to be_a(Numeric)
        expect(recipe.total_time).to be > 0
      end

      it 'handles different time combinations' do
        recipe.prep_time = 15
        recipe.cook_time = 45
        expect(recipe.total_time).to eq(60)
        expect(recipe.total_time).to be_a(Integer)
      end
    end

    describe '#difficulty_level' do
      it 'returns 1 for easy difficulty' do
        recipe.difficulty = 'easy'
        expect(recipe.difficulty_level).to eq(1)
        expect(recipe.difficulty_level).to be_a(Integer)
      end

      it 'returns 2 for medium difficulty' do
        recipe.difficulty = 'medium'
        expect(recipe.difficulty_level).to eq(2)
        expect(recipe.difficulty_level).to be < 5
      end

      it 'returns 3 for hard difficulty' do
        recipe.difficulty = 'hard'
        expect(recipe.difficulty_level).to eq(3)
        expect(recipe.difficulty_level).to be_a(Numeric)
      end

      it 'returns 4 for expert difficulty' do
        recipe.difficulty = 'expert'
        expect(recipe.difficulty_level).to eq(4)
        expect(recipe.difficulty_level).to be > 0
      end
    end

    describe '#ingredient_count' do
      it 'returns 0 when recipe has no ingredients' do
        expect(recipe.ingredient_count).to eq(0)
      end

      it 'returns the correct count when recipe has ingredients' do
        ingredient1 = create(:ingredient)
        ingredient2 = create(:ingredient)

        # Create RecipeIngredient records with quantity
        create(:recipe_ingredient, recipe: recipe, ingredient: ingredient1)
        create(:recipe_ingredient, recipe: recipe, ingredient: ingredient2)

        expect(recipe.ingredient_count).to eq(2)
      end
    end

    describe '#quick_recipe?' do
      it 'returns true when total time is less than 60 minutes' do
        recipe.prep_time = 20
        recipe.cook_time = 30
        expect(recipe.quick_recipe?).to be_truthy
      end

      it 'returns false when total time is 60 minutes or more' do
        recipe.prep_time = 30
        recipe.cook_time = 60
        expect(recipe.quick_recipe?).to be_falsy
      end
    end
  end

  describe 'class methods' do
    describe '.by_difficulty' do
      before do
        @easy_recipe = create(:recipe, difficulty: 'easy', name: 'Easy Recipe')
        @medium_recipe = create(:recipe, difficulty: 'medium', name: 'Medium Recipe')
        @hard_recipe = create(:recipe, difficulty: 'hard', name: 'Hard Recipe')
      end

      it 'returns recipes of the specified difficulty' do
        easy_recipes = Recipe.by_difficulty('easy')
        expect(easy_recipes).to include(@easy_recipe)
        expect(easy_recipes).not_to include(@medium_recipe, @hard_recipe)
      end

      it 'returns an ActiveRecord relation' do
        expect(Recipe.by_difficulty('easy')).to be_a(ActiveRecord::Relation)
      end
    end

    describe '.quick_recipes' do
      before do
        @quick_recipe = create(:recipe, prep_time: 15, cook_time: 30, name: 'Quick Recipe')
        @slow_recipe = create(:recipe, prep_time: 60, cook_time: 120, name: 'Slow Recipe')
      end

      it 'returns recipes with total time less than 60 minutes' do
        quick_recipes = Recipe.quick_recipes
        expect(quick_recipes).to include(@quick_recipe)
        expect(quick_recipes).not_to include(@slow_recipe)
      end

      it 'returns an ActiveRecord relation' do
        expect(Recipe.quick_recipes).to be_a(ActiveRecord::Relation)
      end
    end
  end
end
