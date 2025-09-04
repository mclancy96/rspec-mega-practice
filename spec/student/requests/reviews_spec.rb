require 'rails_helper'

RSpec.describe '/stocks/:stock_id/reviews', type: :request do
  let(:stock) { create(:stock) }
  let(:valid_attributes) do
    {
      rating: 5,
      comment: 'This is an excellent stock with great flavor!',
      reviewer_name: 'John Doe'
    }
  end

  let(:invalid_attributes) do
    {
      rating: 6,
      comment: 'short',
      reviewer_name: ''
    }
  end

  describe 'GET /stocks/:stock_id/reviews' do
    it 'renders a successful response' do
      create(:review, stock: stock)
      get stock_reviews_url(stock)
      expect(response).to be_successful
    end

    it 'shows reviews for the specific stock' do
      create(:review, stock: stock, comment: 'Great stock!')
      other_stock = create(:stock, name: 'Other Stock')
      create(:review, stock: other_stock, comment: 'Different review')

      get stock_reviews_url(stock)
      expect(response.body).to include('Great stock!')
      expect(response.body).not_to include('Different review')
    end
  end

  describe 'GET /stocks/:stock_id/reviews/new' do
    it 'renders a successful response' do
      get new_stock_review_url(stock)
      expect(response).to be_successful
    end
  end

  describe 'POST /stocks/:stock_id/reviews' do
    context 'with valid parameters' do
      it 'creates a new Review' do
        expect do
          post stock_reviews_url(stock), params: { review: valid_attributes }
        end.to change(Review, :count).by(1)
      end

      it 'redirects to the stock' do
        post stock_reviews_url(stock), params: { review: valid_attributes }
        expect(response).to redirect_to(stock_url(stock))
      end

      it 'associates the review with the correct stock' do
        post stock_reviews_url(stock), params: { review: valid_attributes }
        expect(Review.last.stock).to eq(stock)
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new Review' do
        expect do
          post stock_reviews_url(stock), params: { review: invalid_attributes }
        end.to change(Review, :count).by(0)
      end

      it 'renders a 422 response' do
        post stock_reviews_url(stock), params: { review: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end
end
