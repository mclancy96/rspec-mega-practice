require 'rails_helper'

RSpec.describe 'Api::V1::Stocks', type: :request do
  describe 'GET /index' do
    it 'returns http success' do
      get '/api/v1/stocks'
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET /show' do
    it 'returns http success' do
      user = User.create!(name: 'Test User', email: 'testuser@example.com', role: 'manager')
      stock = Stock.create!(
        name: 'Test Stock',
        stock_type: 'beef',
        description: 'A valid description',
        quantity: 50,
        unit: 'liters',
        created_by: user
      )
      get "/api/v1/stocks/#{stock.id}"
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET /statistics' do
    it 'returns http success' do
      get '/api/v1/stocks/statistics'
      expect(response).to have_http_status(:success)
    end
  end
end
