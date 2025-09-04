class Kitchen < ApplicationRecord
  has_many :stock_batches, dependent: :destroy
  has_many :stocks, through: :stock_batches

  validates :name, presence: true, uniqueness: true, length: { minimum: 3, maximum: 100 }
  validates :location, presence: true, length: { minimum: 5, maximum: 200 }
  validates :capacity, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 10000 }
  validates :manager, presence: true, length: { minimum: 2, maximum: 50 }

  def total_stock_quantity
    stock_batches.sum(:quantity)
  end

  def expired_stock_count
    stock_batches.where("expiration_date < ?", Date.current).count
  end

  def capacity_percentage
    (total_stock_quantity.to_f / capacity * 100).round(2)
  end

  def over_capacity?
    total_stock_quantity > capacity
  end

  def self.by_location(location)
    where("location ILIKE ?", "%#{location}%")
  end

  def self.high_capacity
    where("capacity > ?", 1000)
  end
end
