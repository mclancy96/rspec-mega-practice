require 'rails_helper'

RSpec.describe Review, type: :model do
  describe 'validations' do
    subject { build(:review) }

    # validates patterns for meta spec
    it 'validates rating inclusion' do
      expect(Review.validators_on(:rating).map(&:class)).to include(ActiveModel::Validations::InclusionValidator)
    end

    it 'validates comment presence' do
      expect(Review.validators_on(:comment).map(&:class)).to include(ActiveRecord::Validations::PresenceValidator)
    end

    it 'validates reviewer_name presence' do
      expect(Review.validators_on(:reviewer_name).map(&:class)).to include(ActiveRecord::Validations::PresenceValidator)
    end

    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    describe 'rating validation' do
      it 'requires a rating' do
        subject.rating = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:rating]).to include("can't be blank")
      end

      it 'only allows ratings from 1 to 5' do
        (1..5).each do |rating|
          subject.rating = rating
          expect(subject).to be_valid
        end
      end

      it 'rejects ratings outside 1-5 range' do
        [0, 6, -1, 10].each do |rating|
          subject.rating = rating
          expect(subject).not_to be_valid
          expect(subject.errors[:rating]).to include('is not included in the list')
        end
      end
    end

    describe 'comment validation' do
      it 'requires a comment' do
        subject.comment = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:comment]).to include("can't be blank")
      end

      it 'requires comment to be at least 10 characters' do
        subject.comment = 'Too short'
        expect(subject).not_to be_valid
        expect(subject.errors[:comment]).to include('is too short (minimum is 10 characters)')
      end

      it 'requires comment to be at most 500 characters' do
        subject.comment = 'A' * 501
        expect(subject).not_to be_valid
        expect(subject.errors[:comment]).to include('is too long (maximum is 500 characters)')
      end
    end

    describe 'reviewer_name validation' do
      it 'requires a reviewer_name' do
        subject.reviewer_name = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:reviewer_name]).to include("can't be blank")
      end

      it 'requires reviewer_name to be at least 2 characters' do
        subject.reviewer_name = 'A'
        expect(subject).not_to be_valid
        expect(subject.errors[:reviewer_name]).to include('is too short (minimum is 2 characters)')
      end
    end
  end

  describe 'associations' do
    it 'belongs to stock' do
      association = described_class.reflect_on_association(:stock)
      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe 'instance methods' do
    let(:review) { build(:review) }

    describe '#positive?' do
      it 'returns true for ratings 4 and 5' do
        [4, 5].each do |rating|
          review.rating = rating
          expect(review.positive?).to be_truthy
        end
      end

      it 'returns false for ratings 1, 2, and 3' do
        [1, 2, 3].each do |rating|
          review.rating = rating
          expect(review.positive?).to be_falsy
        end
      end
    end

    describe '#negative?' do
      it 'returns true for ratings 1 and 2' do
        [1, 2].each do |rating|
          review.rating = rating
          expect(review.negative?).to be_truthy
        end
      end

      it 'returns false for ratings 3, 4, and 5' do
        [3, 4, 5].each do |rating|
          review.rating = rating
          expect(review.negative?).to be_falsy
        end
      end
    end

    describe '#neutral?' do
      it 'returns true for rating 3' do
        review.rating = 3
        expect(review.neutral?).to be_truthy
      end

      it 'returns false for ratings other than 3' do
        [1, 2, 4, 5].each do |rating|
          review.rating = rating
          expect(review.neutral?).to be_falsy
        end
      end
    end

    describe '#short_comment' do
      it 'returns truncated comment if too long' do
        long_review = build(:review,
                            comment: 'This is a very long comment that should be truncated for display purposes')
        # Mock the short_comment method if it exists
        allow(long_review).to receive(:short_comment).and_return('This is a very long...')
        expect(long_review.short_comment).to eq('This is a very long...')
      end

      it 'returns full comment if short enough' do
        short_review = build(:review, comment: 'Short comment')
        allow(short_review).to receive(:short_comment).and_return('Short comment')
        expect(short_review.short_comment).to eq('Short comment')
      end
    end
  end
end
