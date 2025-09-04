class Recipe < ApplicationRecord
  belongs_to :stock
  has_many :recipe_ingredients, dependent: :destroy
  has_many :ingredients, through: :recipe_ingredients

  validates :name, presence: true, length: { minimum: 5, maximum: 100 }
  validates :instructions, presence: true, length: { minimum: 20 }
  validates :prep_time, presence: true, numericality: { greater_than: 0, less_than: 1440 }
  validates :cook_time, presence: true, numericality: { greater_than: 0, less_than: 1440 }
  validates :difficulty, presence: true, inclusion: { in: %w[easy medium hard expert] }

  def total_time
    prep_time + cook_time
  end

  def difficulty_level
    case difficulty
    when "easy" then 1
    when "medium" then 2
    when "hard" then 3
    when "expert" then 4
    end
  end

  def ingredient_count
    ingredients.count
  end

  def quick_recipe?
    total_time < 60
  end

  def self.by_difficulty(level)
    where(difficulty: level)
  end

  def self.quick_recipes
    where("prep_time + cook_time < ?", 60)
  end
end
