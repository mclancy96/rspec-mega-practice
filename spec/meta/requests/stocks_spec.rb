require 'rails_helper'

RSpec.describe '[LAB CHECKER] Stocks Controller Request Spec Requirements', type: :request do
  let(:student_spec_file) { Rails.root.join('spec', 'student', 'requests', 'stocks_spec.rb') }
  let(:student_spec_content) { File.read(student_spec_file) }

  describe 'Stocks request spec file' do
    it 'exists in the correct location' do
      expect(File.exist?(student_spec_file)).to be true
    end

    it 'contains describe block for stocks requests' do
      expect(student_spec_content).to match(/describe.*stocks|describe.*Stocks/)
    end

    it 'has specs for GET requests' do
      get_patterns = [
        /get.*stocks|GET.*stocks/,
        /get.*\/stocks/,
        /stocks_path|stocks_url/
      ]

      expect(get_patterns.any? { |pattern| student_spec_content.match(pattern) }).to be true
    end

    it 'has specs for POST requests' do
      post_patterns = [
        /post.*stocks|POST.*stocks/,
        /post.*\/stocks/
      ]

      expect(post_patterns.any? { |pattern| student_spec_content.match(pattern) }).to be true
    end

    it 'tests response status codes' do
      status_patterns = [
        /expect.*response.*to.*have_http_status/,
        /response.*status.*200|201|302|422/,
        /be_successful|be_redirect/
      ]

      expect(status_patterns.any? { |pattern| student_spec_content.match(pattern) }).to be true
    end

    it 'tests response content' do
      content_patterns = [
        /response\.body/,
        /assigns\(/,
        /expect.*response.*to.*include|contain|match/
      ]

      expect(content_patterns.any? { |pattern| student_spec_content.match(pattern) }).to be true
    end

    it 'tests different HTTP methods' do
      methods = [ 'get', 'post', 'patch', 'put', 'delete' ]
      method_count = methods.count { |method| student_spec_content.include?(method) }
      expect(method_count).to be >= 3, "Expected at least 3 HTTP methods, found #{method_count}"
    end

    it 'has at least 8 individual test cases' do
      it_count = student_spec_content.scan(/^\s*it\s+["']/).length
      expect(it_count).to be >= 8, "Expected at least 8 'it' blocks, found #{it_count}"
    end

    it 'uses context blocks for different scenarios' do
      context_count = student_spec_content.scan(/context|describe/).length
      expect(context_count).to be >= 3, "Expected at least 3 context/describe blocks"
    end

    it 'tests valid and invalid requests' do
      expect(student_spec_content).to match(/valid|invalid|error/)
    end

    it 'uses proper request spec helpers' do
      helpers = [ 'get', 'post', 'patch', 'delete', 'response', 'request' ]
      helper_count = helpers.count { |helper| student_spec_content.include?(helper) }
      expect(helper_count).to be >= 3
    end

    it 'tests custom routes like search or low_stock' do
      custom_routes = [ 'search', 'low_stock', 'low_stock_alert' ]
      expect(custom_routes.any? { |route| student_spec_content.include?(route) }).to be true
    end
  end

  describe 'Actual request functionality' do
    let!(:user) { User.create!(name: "Test User", email: "test@example.com", role: "admin") }
    let!(:stock) { Stock.create!(name: "Test Stock", stock_type: "chicken", description: "Test description", quantity: 50, unit: "liters", created_by: user) }

    it 'tests that GET /stocks works' do
      get stocks_path
      expect(response).to have_http_status(:success)
    end

    it 'tests that POST /stocks can create a stock' do
      stock_params = {
        stock: {
          name: "New Stock",
          stock_type: "beef",
          description: "New description",
          quantity: 25,
          unit: "liters",
          created_by_id: user.id
        }
      }

      expect {
        post stocks_path, params: stock_params
      }.to change(Stock, :count).by(1)
    end
  end
end
