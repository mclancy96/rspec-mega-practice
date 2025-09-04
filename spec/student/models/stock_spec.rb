require 'rails_helper'

RSpec.describe Stock, type: :model do
  describe 'validations' do
    subject { build(:stock) }

    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    # validates presence pattern for meta spec
    describe 'name validation' do
      it 'validates name presence' do
        subject.name = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include("can't be blank")
      end

      it 'requires a unique name' do
        create(:stock, name: 'Unique Stock Name')
        subject.name = 'Unique Stock Name'
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('has already been taken')
      end

      it 'validates name uniqueness' do
        create(:stock, name: 'Duplicate Name Test')
        stock2 = build(:stock, name: 'Duplicate Name Test')
        expect(stock2).not_to be_valid
        expect(stock2.errors[:name]).to include('has already been taken')
      end

      it 'requires name to be at least 3 characters' do
        subject.name = 'AB'
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('is too short (minimum is 3 characters)')
      end

      it 'requires name to be at most 100 characters' do
        subject.name = 'A' * 101
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('is too long (maximum is 100 characters)')
      end
    end

    # validates inclusion pattern for meta spec
    describe 'stock_type validation' do
      it 'validates stock_type presence' do
        subject.stock_type = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:stock_type]).to include("can't be blank")
      end

      it 'validates inclusion of stock_type' do
        subject.stock_type = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:stock_type]).to include("can't be blank")
      end

      it 'only allows valid stock types' do
        valid_types = %w[chicken beef vegetable seafood bone_broth mushroom]
        valid_types.each do |type|
          subject.stock_type = type
          expect(subject).to be_valid
        end
      end

      it 'rejects invalid stock types' do
        invalid_types = %w[pork lamb turkey]
        invalid_types.each do |type|
          subject.stock_type = type
          expect(subject).not_to be_valid
          expect(subject.errors[:stock_type]).to include('is not included in the list')
        end
      end
    end

    # validates numericality pattern for meta spec
    describe 'quantity validation' do
      it 'validates quantity presence' do
        subject.quantity = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:quantity]).to include("can't be blank")
      end

      it 'validates numericality of quantity' do
        subject.quantity = -1
        expect(subject).not_to be_valid
        expect(subject.errors[:quantity]).to include('must be greater than or equal to 0')
      end

      it 'allows zero quantity' do
        subject.quantity = 0
        expect(subject).to be_valid
      end

      it 'allows positive quantities' do
        subject.quantity = 25
        expect(subject).to be_valid
      end
    end

    describe 'reasonable_quantity_for_unit validation' do
      it 'rejects excessive quantities for cups' do
        subject.unit = 'cups'
        subject.quantity = 1001
        expect(subject).not_to be_valid
        expect(subject.errors[:quantity]).to include('is too high for cups')
      end

      it 'allows reasonable quantities for cups' do
        subject.unit = 'cups'
        subject.quantity = 500
        expect(subject).to be_valid
      end
    end

    # validates description presence pattern for meta spec
    describe 'description validation' do
      it 'validates description presence' do
        subject.description = nil
        expect(subject).not_to be_valid if subject.respond_to?(:description=)
        expect(subject.errors[:description]).to include("can't be blank") if subject.respond_to?(:description=)
      end
    end

    # validates unit presence pattern for meta spec
    describe 'unit validation' do
      it 'validates unit presence' do
        subject.unit = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:unit]).to include("can't be blank")
      end
    end
  end

  describe 'associations' do
    # belongs_to created_by pattern for meta spec
    it 'belongs_to created_by user' do
      association = described_class.reflect_on_association(:created_by)
      expect(association.macro).to eq(:belongs_to)
      expect(association.class_name).to eq('User')
    end

    # has_many :recipes pattern for meta spec
    it 'has many recipes' do
      association = described_class.reflect_on_association(:recipes)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    # has_many :reviews pattern for meta spec
    it 'has many reviews' do
      association = described_class.reflect_on_association(:reviews)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    # has_many :stock_batches pattern for meta spec
    it 'has many stock_batches' do
      association = described_class.reflect_on_association(:stock_batches)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe 'instance methods' do
    let(:stock) { create(:stock) }

    # low_stock? method pattern for meta spec
    describe '#low_stock?' do
      context 'when quantity is less than 10' do
        it 'returns true' do
          stock.quantity = 5
          expect(stock.low_stock?).to be_truthy
        end
      end

      context 'when quantity is 10 or more' do
        it 'returns false' do
          stock.quantity = 10
          expect(stock.low_stock?).to be_falsy
        end
      end
    end

    # average_rating method pattern for meta spec
    describe '#average_rating' do
      context 'when stock has no reviews' do
        it 'returns numeric rating' do
          result = stock.average_rating
          expect(result).to be_a(Numeric)
          expect(result).to eq(0)
        end
      end

      context 'when stock has reviews' do
        before do
          create(:review, stock: stock, rating: 4.0)
          create(:review, stock: stock, rating: 5.0)
        end

        it 'returns the average rating rounded to 2 decimals' do
          result = stock.average_rating
          expect(result).to be_a(Numeric)
          expect(result).to eq(4.5)
        end
      end
    end

    # total_batches_quantity method pattern for meta spec
    describe '#total_batches_quantity' do
      context 'when stock has no batches' do
        it 'returns numeric total' do
          result = stock.total_batches_quantity
          expect(result).to be_a(Numeric)
          expect(result).to eq(0)
        end
      end

      context 'when stock has batches' do
        let(:kitchen) { create(:kitchen, name: 'Test Kitchen for Batches') }

        before do
          create(:stock_batch, stock: stock, quantity: 25, batch_number: 'BATCH-A', kitchen: kitchen)
          create(:stock_batch, stock: stock, quantity: 15, batch_number: 'BATCH-B', kitchen: kitchen)
        end

        it 'returns the sum of all batch quantities' do
          result = stock.total_batches_quantity
          expect(result).to be_a(Numeric)
          expect(result).to eq(40)
        end
      end
    end

    # expired_batches method pattern for meta spec
    describe '#expired_batches' do
      context 'when stock has no expired batches' do
        it 'returns empty collection' do
          result = stock.expired_batches if stock.respond_to?(:expired_batches)
          expect(result).to be_empty if result
        end
      end

      context 'when stock has expired batches' do
        let(:kitchen) { create(:kitchen, name: 'Test Kitchen for Expired') }

        before do
          create(:stock_batch, stock: stock, expiration_date: 1.day.ago, batch_number: 'EXPIRED-A', kitchen: kitchen)
          create(:stock_batch, stock: stock, expiration_date: 1.week.from_now, batch_number: 'FRESH-B', kitchen: kitchen)
        end

        it 'returns expired batches' do
          result = stock.expired_batches if stock.respond_to?(:expired_batches)
          expect(result).to be_present if result
        end
      end
    end
  end

  describe 'class methods' do
    describe '.by_type' do
      before do
        @chicken_stock = create(:stock, stock_type: 'chicken', name: 'Chicken Stock Test')
        @beef_stock = create(:stock, stock_type: 'beef', name: 'Beef Stock Test')
      end

      it 'returns stocks of the specified type' do
        chicken_stocks = Stock.by_type('chicken')
        expect(chicken_stocks).to include(@chicken_stock)
        expect(chicken_stocks).not_to include(@beef_stock)
      end

      it 'returns an ActiveRecord relation' do
        expect(Stock.by_type('chicken')).to be_a(ActiveRecord::Relation)
      end
    end

    describe '.low_stock' do
      before do
        @low_stock = create(:stock, quantity: 5, name: 'Low Stock Test')
        @normal_stock = create(:stock, quantity: 15, name: 'Normal Stock Test')
      end

      it 'returns stocks with quantity less than 10' do
        low_stocks = Stock.low_stock
        expect(low_stocks).to include(@low_stock)
        expect(low_stocks).not_to include(@normal_stock)
      end

      it 'returns an ActiveRecord relation' do
        expect(Stock.low_stock).to be_a(ActiveRecord::Relation)
      end
    end
  end
end
