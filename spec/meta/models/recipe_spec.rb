require 'rails_helper'

RSpec.describe '[LAB CHECKER] Recipe Model Spec Requirements', type: :model do
  let(:student_spec_file) { Rails.root.join('spec', 'student', 'models', 'recipe_spec.rb') }
  let(:student_spec_content) { File.read(student_spec_file) }

  describe 'Recipe model spec file' do
    it 'exists in the correct location' do
      expect(File.exist?(student_spec_file)).to be true
    end

    it 'has specs for associations' do
      association_patterns = [
        /belongs_to.*stock/,
        /has_many.*recipe_ingredients/,
        /has_many.*ingredients.*through/
      ]

      association_patterns.each do |pattern|
        expect(student_spec_content).to match(pattern), "Missing association spec matching #{pattern}"
      end
    end

    it 'has specs for validations' do
      validation_patterns = [
        /validates.*name.*presence/,
        /validates.*instructions.*presence/,
        /validates.*prep_time.*presence/,
        /validates.*cook_time.*presence/,
        /validates.*difficulty.*presence/
      ]

      validation_patterns.each do |pattern|
        expect(student_spec_content).to match(pattern), "Missing validation spec matching #{pattern}"
      end
    end

    it 'has specs for calculated methods' do
      method_patterns = [
        /total_time/,
        /difficulty_level/,
        /ingredient_count/,
        /quick_recipe\?/
      ]

      method_patterns.each do |pattern|
        expect(student_spec_content).to match(pattern), "Missing method spec for #{pattern}"
      end
    end

    it 'has specs for class methods' do
      expect(student_spec_content).to match(/by_difficulty|quick_recipes/)
    end

    it 'has at least 12 individual test cases' do
      it_count = student_spec_content.scan(/^\s*it\s+["']/).length
      expect(it_count).to be >= 12, "Expected at least 12 'it' blocks, found #{it_count}"
    end

    it 'tests different difficulty levels' do
      difficulties = [ 'easy', 'medium', 'hard', 'expert' ]
      expect(difficulties.any? { |diff| student_spec_content.include?(diff) }).to be true
    end

    it 'uses proper numerical matchers' do
      expect(student_spec_content).to match(/be_a.*Numeric|be_.*Integer|be_.*Float|be >|be </)
    end
  end

  describe 'Actual Recipe functionality being tested' do
    let(:user) { User.create!(name: "Chef", email: "chef@test.com", role: "chef") }
    let(:stock) { Stock.create!(name: "Test Stock", stock_type: "chicken", description: "Test", quantity: 50, unit: "liters", created_by: user) }
    let(:recipe) { Recipe.new(name: "Test Recipe", stock: stock, instructions: "Test instructions", prep_time: 30, cook_time: 60, difficulty: "medium") }

    it 'tests that total_time returns a number' do
      expect(recipe.total_time).to be_a(Numeric)
    end

    it 'tests that difficulty_level returns a number' do
      expect(recipe.difficulty_level).to be_a(Numeric)
    end

    it 'tests that quick_recipe? returns a boolean' do
      expect([ true, false ]).to include(recipe.quick_recipe?)
    end
  end
end
