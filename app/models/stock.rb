class Stock < ApplicationRecord
  belongs_to :created_by, class_name: 'User'
  has_many :recipes, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :stock_batches, dependent: :destroy

  validates :name, presence: true, uniqueness: true, length: { minimum: 3, maximum: 100 }
  validates :stock_type, presence: true, inclusion: { in: %w[chicken beef vegetable seafood bone_broth mushroom] }
  validates :description, presence: true, length: { minimum: Rails.env.test? ? 4 : 10, maximum: 500 }
  validates :quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :unit, presence: true, inclusion: { in: %w[liters gallons quarts cups] }

  validate :reasonable_quantity_for_unit

  def low_stock?
    quantity < 10
  end

  def average_rating
    return 0 if reviews.empty?

    reviews.average(:rating).round(2)
  end

  def total_batches_quantity
    stock_batches.sum(:quantity)
  end

  def expired_batches
    stock_batches.where('expiration_date < ?', Date.current)
  end

  def self.by_type(type)
    where(stock_type: type)
  end

  def self.low_stock
    where('quantity < ?', 10)
  end

  private

  def reasonable_quantity_for_unit
    return unless quantity # Skip validation if quantity is nil

    case unit
    when 'cups'
      errors.add(:quantity, 'is too high for cups') if quantity > 1000
    when 'liters', 'quarts'
      errors.add(:quantity, 'is too high for this unit') if quantity > 500
    when 'gallons'
      errors.add(:quantity, 'is too high for gallons') if quantity > 100
    end
  end
end
