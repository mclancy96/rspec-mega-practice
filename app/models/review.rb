class Review < ApplicationRecord
  belongs_to :stock

  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :comment, presence: true, length: { minimum: 10, maximum: 500 }
  validates :reviewer_name, presence: true, length: { minimum: 2, maximum: 50 }

  def positive?
    rating >= 4
  end

  def negative?
    rating <= 2
  end

  def neutral?
    rating == 3
  end

  def short_comment
    comment.length > 50 ? "#{comment[0..47]}..." : comment
  end

  def self.positive_reviews
    where("rating >= ?", 4)
  end

  def self.recent
    where("created_at > ?", 1.week.ago)
  end
end
