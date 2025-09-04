class User < ApplicationRecord
  has_many :stocks, foreign_key: :created_by_id, dependent: :destroy

  validates :name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true, inclusion: { in: %w[admin manager chef assistant] }

  def full_stock_count
    stocks.sum(:quantity)
  end

  def high_quantity_stocks
    stocks.where("quantity > ?", 100)
  end

  def admin?
    role == "admin"
  end

  def can_create_stocks?
    %w[admin manager chef].include?(role)
  end
end
