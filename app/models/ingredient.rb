class Ingredient < ApplicationRecord
  has_many :recipe_ingredients, dependent: :destroy
  has_many :recipes, through: :recipe_ingredients

  validates :name, presence: true, uniqueness: true, length: { minimum: 2, maximum: 50 }
  validates :category, presence: true, inclusion: { in: %w[meat vegetable herb spice seasoning bone liquid] }
  validates :unit, presence: true, inclusion: { in: %w[grams ounces pounds cups tablespoons teaspoons pieces] }

  def recipe_count
    recipes.count
  end

  def popular?
    recipe_count > 5
  end

  def self.by_category(category)
    where(category: category)
  end

  def self.popular_ingredients
    joins(:recipe_ingredients)
      .group("ingredients.id")
      .having("COUNT(recipe_ingredients.id) > ?", 3)
  end
end
