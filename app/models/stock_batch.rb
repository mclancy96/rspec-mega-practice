class StockBatch < ApplicationRecord
  belongs_to :stock
  belongs_to :kitchen

  validates :batch_number, presence: true, uniqueness: true
  validates :production_date, presence: true
  validates :expiration_date, presence: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }

  validate :expiration_after_production
  validate :reasonable_shelf_life

  def expired?
    expiration_date < Date.current
  end

  def days_until_expiration
    (expiration_date - Date.current).to_i
  end

  def shelf_life_days
    (expiration_date - production_date).to_i
  end

  def expires_soon?
    days_until_expiration <= 3 && days_until_expiration > 0
  end

  def age_in_days
    (Date.current - production_date).to_i
  end

  def self.expired
    where('expiration_date < ?', Date.current)
  end

  def self.expiring_soon
    where(expiration_date: Date.current..7.days.from_now)
  end

  private

  def expiration_after_production
    return unless production_date && expiration_date

    return unless expiration_date <= production_date

    errors.add(:expiration_date, 'must be after production date')
  end

  def reasonable_shelf_life
    return unless production_date && expiration_date

    shelf_life = (expiration_date - production_date).to_i
    if shelf_life > 365
      errors.add(:expiration_date, 'shelf life cannot exceed 1 year')
    elsif shelf_life < 1
      errors.add(:expiration_date, 'shelf life must be at least 1 day')
    end
  end
end
