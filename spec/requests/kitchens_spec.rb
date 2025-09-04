require 'rails_helper'

RSpec.describe "Kitchens", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/kitchens/index"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      get "/kitchens/show"
      expect(response).to have_http_status(:success)
    end
  end

end
