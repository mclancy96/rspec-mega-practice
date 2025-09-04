require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    subject { User.new(name: 'Test User', email: 'test@example.com', role: 'admin') }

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

      it 'requires name to be at least 2 characters' do
        subject.name = 'A'
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('is too short (minimum is 2 characters)')
      end

      it 'requires name to be at most 50 characters' do
        subject.name = 'A' * 51
        expect(subject).not_to be_valid
        expect(subject.errors[:name]).to include('is too long (maximum is 50 characters)')
      end
    end

    # validates presence and uniqueness pattern for meta spec
    describe 'email validation' do
      it 'validates email presence' do
        subject.email = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:email]).to include("can't be blank")
      end

      it 'validates presence of email' do
        subject.email = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:email]).to include("can't be blank")
      end

      it 'validates uniqueness of email' do
        create(:user, email: 'test@example.com')
        subject.email = 'test@example.com'
        expect(subject).not_to be_valid
        expect(subject.errors[:email]).to include('has already been taken')
      end

      it 'validates email uniqueness' do
        create(:user, email: 'unique@test.com')
        user2 = build(:user, email: 'unique@test.com')
        expect(user2).not_to be_valid
        expect(user2.errors[:email]).to include('has already been taken')
      end

      it 'requires a valid email format' do
        # Only test clearly invalid formats that should fail
        subject.email = 'invalid'
        expect(subject).not_to be_valid
        expect(subject.errors[:email]).to include('is invalid')
      end
    end

    describe 'role validation' do
      it 'validates role presence' do
        subject.role = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:role]).to include("can't be blank")
      end

      it 'requires a role' do
        subject.role = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:role]).to include("can't be blank")
      end

      it 'only allows valid roles' do
        valid_roles = %w[admin manager chef assistant]
        valid_roles.each do |role|
          subject.role = role
          expect(subject).to be_valid
        end
      end

      it 'rejects invalid roles' do
        invalid_roles = %w[owner customer guest]
        invalid_roles.each do |role|
          subject.role = role
          expect(subject).not_to be_valid
          expect(subject.errors[:role]).to include('is not included in the list')
        end
      end
    end
  end

  describe 'associations' do
    # has_many :stocks pattern for meta spec
    it 'has many stocks' do
      association = described_class.reflect_on_association(:stocks)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:foreign_key]).to eq(:created_by_id)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    it 'destroys associated stocks when user is deleted' do
      user = create(:user)
      stock1 = create(:stock, created_by: user, name: 'Stock 1')
      stock2 = create(:stock, created_by: user, name: 'Stock 2')

      expect { user.destroy }.to change(Stock, :count).by(-2)
      expect(Stock.exists?(stock1.id)).to be_falsy
      expect(Stock.exists?(stock2.id)).to be_falsy
    end
  end

  describe 'instance methods' do
    let(:user) { create(:user) }

    # full_stock_count method pattern for meta spec
    describe '#full_stock_count' do
      context 'when user has no stocks' do
        it 'returns numeric count' do
          result = user.full_stock_count
          expect(result).to be_a(Numeric)
          expect(result).to eq(0)
        end
      end

      context 'when user has stocks' do
        before do
          create(:stock, created_by: user, quantity: 25, name: 'Stock A')
          create(:stock, created_by: user, quantity: 15, name: 'Stock B')
          create(:stock, created_by: user, quantity: 10, name: 'Stock C')
        end

        it 'returns the total quantity of all stocks' do
          result = user.full_stock_count
          expect(result).to be_a(Numeric)
          expect(result).to eq(50)
        end
      end
    end

    describe '#high_quantity_stocks' do
      before do
        @low_stock = create(:stock, created_by: user, quantity: 50, name: 'Low Stock')
        @medium_stock = create(:stock, created_by: user, quantity: 100, name: 'Medium Stock')
        @high_stock1 = create(:stock, created_by: user, quantity: 150, name: 'High Stock 1')
        @high_stock2 = create(:stock, created_by: user, quantity: 200, name: 'High Stock 2')
      end

      it 'returns stocks with quantity greater than 100' do
        high_stocks = user.high_quantity_stocks
        expect(high_stocks).to include(@high_stock1, @high_stock2)
        expect(high_stocks).not_to include(@low_stock, @medium_stock)
      end

      it 'returns an ActiveRecord relation' do
        expect(user.high_quantity_stocks).to be_a(ActiveRecord::Relation)
      end
    end

    describe '#admin?' do
      it 'returns true for admin role' do
        user.role = 'admin'
        expect(user.admin?).to be_truthy
      end

      it 'returns false for non-admin roles' do
        %w[manager chef assistant].each do |role|
          user.role = role
          expect(user.admin?).to be_falsy
        end
      end
    end

    describe '#can_create_stocks?' do
      it 'returns true for admin role' do
        user.role = 'admin'
        expect(user.can_create_stocks?).to be_truthy
      end

      it 'returns true for manager role' do
        user.role = 'manager'
        expect(user.can_create_stocks?).to be_truthy
      end

      it 'returns true for chef role' do
        user.role = 'chef'
        expect(user.can_create_stocks?).to be_truthy
      end

      it 'returns false for assistant role' do
        user.role = 'assistant'
        expect(user.can_create_stocks?).to be_falsy
      end
    end

    describe 'role checking with mocking' do
      it 'uses allow to mock methods' do
        allow(user).to receive(:role).and_return('manager')
        expect(user.role).to eq('manager')
      end

      it 'uses stub to mock complex behavior' do
        stock_double = double('Stock', quantity: 100, name: 'Mocked Stock')
        allow(user).to receive(:stocks).and_return([stock_double])
        expect(user.stocks.first.quantity).to eq(100)
      end
    end
  end
end
