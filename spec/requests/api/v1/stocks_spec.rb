require 'rails_helper'

RSpec.describe "Api::V1::Stocks", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/api/v1/stocks/index"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      get "/api/v1/stocks/show"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /statistics" do
    it "returns http success" do
      get "/api/v1/stocks/statistics"
      expect(response).to have_http_status(:success)
    end
  end

end
