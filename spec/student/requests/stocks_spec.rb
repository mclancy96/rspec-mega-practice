require 'rails_helper'

RSpec.describe '/stocks', type: :request do
  let(:user) { create(:user) }
  let(:valid_attributes) do
    {
      name: 'New Stock',
      stock_type: 'chicken',
      description: 'A delicious new chicken stock for testing',
      quantity: 25,
      unit: 'liters',
      created_by_id: user.id
    }
  end

  let(:invalid_attributes) do
    {
      name: '',
      stock_type: 'invalid',
      description: 'short',
      quantity: -1,
      unit: 'invalid'
    }
  end

  describe 'GET /index' do
    it 'renders a successful response' do
      create(:stock)
      get stocks_url
      expect(response).to be_successful
    end

    it 'filters by stock type' do
      create(:stock, stock_type: 'chicken', name: 'Chicken Stock')
      create(:stock, stock_type: 'beef', name: 'Beef Stock')

      get stocks_url, params: { type: 'chicken' }
      expect(response).to be_successful
      expect(response.body).to include('Chicken Stock')
      expect(response.body).not_to include('Beef Stock')
    end

    it 'filters by search term' do
      create(:stock, name: 'Premium Chicken Stock')
      create(:stock, name: 'Basic Beef Broth')

      get stocks_url, params: { search: 'Premium' }
      expect(response).to be_successful
      expect(response.body).to include('Premium Chicken Stock')
      expect(response.body).not_to include('Basic Beef Broth')
    end
  end

  describe 'GET /show' do
    it 'renders a successful response' do
      stock = create(:stock)
      get stock_url(stock)
      expect(response).to be_successful
    end

    it 'includes reviews' do
      stock = create(:stock)
      create(:review, stock: stock, comment: 'Great stock!')

      get stock_url(stock)
      expect(response).to be_successful
      expect(response.body).to include('Great stock!')
    end
  end

  describe 'GET /new' do
    it 'renders a successful response' do
      get new_stock_url
      expect(response).to be_successful
    end
  end

  describe 'GET /edit' do
    it 'renders a successful response' do
      stock = create(:stock)
      get edit_stock_url(stock)
      expect(response).to be_successful
    end
  end

  describe 'POST /create' do
    context 'with valid parameters' do
      it 'creates a new Stock' do
        expect do
          post stocks_url, params: { stock: valid_attributes }
        end.to change(Stock, :count).by(1)
      end

      it 'redirects to the created stock' do
        post stocks_url, params: { stock: valid_attributes }
        expect(response).to redirect_to(stock_url(Stock.last))
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new Stock' do
        expect do
          post stocks_url, params: { stock: invalid_attributes }
        end.to change(Stock, :count).by(0)
      end

      it 'renders a 422 response' do
        post stocks_url, params: { stock: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'PATCH/PUT /update' do
    context 'with valid parameters' do
      let(:new_attributes) do
        { name: 'Updated Stock Name', quantity: 75 }
      end

      it 'updates the requested stock' do
        stock = create(:stock)
        patch stock_url(stock), params: { stock: new_attributes }
        stock.reload
        expect(stock.name).to eq('Updated Stock Name')
        expect(stock.quantity).to eq(75)
      end

      it 'redirects to the stock' do
        stock = create(:stock)
        patch stock_url(stock), params: { stock: new_attributes }
        expect(response).to redirect_to(stock_url(stock))
      end
    end

    context 'with invalid parameters' do
      it 'renders a 422 response' do
        stock = create(:stock)
        patch stock_url(stock), params: { stock: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'DELETE /destroy' do
    it 'destroys the requested stock' do
      stock = create(:stock)
      expect do
        delete stock_url(stock)
      end.to change(Stock, :count).by(-1)
    end

    it 'redirects to the stocks list' do
      stock = create(:stock)
      delete stock_url(stock)
      expect(response).to redirect_to(stocks_url)
    end
  end
end
