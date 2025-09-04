require 'rails_helper'

RSpec.describe '/api/v1/stocks', type: :request do
  describe 'GET /api/v1/stocks' do
    it 'returns a successful response' do
      get '/api/v1/stocks'
      expect(response).to be_successful
    end

    it 'returns JSON format' do
      create(:stock, name: 'Test Stock')
      get '/api/v1/stocks'
      expect(response.content_type).to include('application/json')
    end

    it 'returns all stocks' do
      create(:stock, name: 'Stock 1')
      create(:stock, name: 'Stock 2')

      get '/api/v1/stocks'
      json_response = JSON.parse(response.body)

      expect(json_response.length).to eq(2)
      expect(json_response.first['name']).to eq('Stock 1')
      expect(json_response.second['name']).to eq('Stock 2')
    end

    it 'filters by stock type' do
      create(:stock, stock_type: 'chicken', name: 'Chicken Stock')
      create(:stock, stock_type: 'beef', name: 'Beef Stock')

      get '/api/v1/stocks', params: { type: 'chicken' }
      json_response = JSON.parse(response.body)

      expect(json_response.length).to eq(1)
      expect(json_response.first['name']).to eq('Chicken Stock')
    end
  end

  describe 'GET /api/v1/stocks/:id' do
    it 'returns a successful response' do
      stock = create(:stock)
      get "/api/v1/stocks/#{stock.id}"
      expect(response).to be_successful
    end

    it 'returns the stock in JSON format' do
      stock = create(:stock, name: 'Test Stock')
      get "/api/v1/stocks/#{stock.id}"

      expect(response.content_type).to include('application/json')
      json_response = JSON.parse(response.body)
      expect(json_response['name']).to eq('Test Stock')
    end

    it 'returns 404 for non-existent stock' do
      get '/api/v1/stocks/99999'
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'GET /api/v1/stocks/statistics' do
    before do
      create(:stock, stock_type: 'chicken', quantity: 50)
      create(:stock, stock_type: 'beef', quantity: 5) # low stock
      create(:stock, stock_type: 'chicken', quantity: 30)
    end

    it 'returns statistics in JSON format' do
      get '/api/v1/stocks/statistics'
      expect(response).to be_successful
      expect(response.content_type).to include('application/json')
    end

    it 'returns correct statistics' do
      get '/api/v1/stocks/statistics'
      json_response = JSON.parse(response.body)

      expect(json_response['total_stocks']).to eq(3)
      expect(json_response['total_quantity']).to eq(85)
      expect(json_response['low_stock_count']).to eq(1)
      expect(json_response['stock_types']['chicken']).to eq(2)
      expect(json_response['stock_types']['beef']).to eq(1)
    end
  end
end
