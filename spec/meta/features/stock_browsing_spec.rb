require 'rails_helper'

RSpec.describe '[LAB CHECKER] Stock Browsing Feature Spec Requirements', type: :feature do
  let(:student_spec_file) { Rails.root.join('spec', 'student', 'features', 'stock_browsing_spec.rb') }
  let(:student_spec_content) { File.read(student_spec_file) }

  describe 'Stock browsing feature spec file' do
    it 'exists in the correct location' do
      expect(File.exist?(student_spec_file)).to be true
    end

    it 'contains feature describe block' do
      expect(student_spec_content).to match(/describe.*feature|feature.*["'].*["']/)
    end

    it 'has scenario blocks' do
      scenario_count = student_spec_content.scan(/scenario|it/).length
      expect(scenario_count).to be >= 3, "Expected at least 3 scenarios"
    end

    it 'uses Capybara DSL methods' do
      capybara_methods = [ 'visit', 'click_link', 'click_button', 'fill_in', 'have_content', 'expect' ]
      found_methods = capybara_methods.count { |method| student_spec_content.include?(method) }
      expect(found_methods).to be >= 4, "Expected at least 4 Capybara methods"
    end

    it 'tests page content' do
      content_matchers = [ 'have_content', 'have_text', 'have_link', 'have_button' ]
      expect(content_matchers.any? { |matcher| student_spec_content.include?(matcher) }).to be true
    end

    it 'tests user navigation' do
      navigation_words = [ 'visit', 'click', 'navigate', 'browse' ]
      expect(navigation_words.any? { |word| student_spec_content.include?(word) }).to be true
    end

    it 'tests stock listing functionality' do
      expect(student_spec_content).to match(/stock.*list|list.*stock|browse.*stock/)
    end

    it 'tests search functionality' do
      expect(student_spec_content).to match(/search|filter/)
    end

    it 'uses proper feature spec structure' do
      expect(student_spec_content).to match(/feature|Feature/)
    end

    it 'has background or before setup' do
      expect(student_spec_content).to match(/background|before|given/)
    end
  end

  describe 'Actual feature functionality' do
    let!(:user) { User.create!(name: "Test User", email: "test@example.com", role: "admin") }
    let!(:stock) { Stock.create!(name: "Test Chicken Stock", stock_type: "chicken", description: "Delicious test stock", quantity: 50, unit: "liters", created_by: user) }

    it 'can visit the stocks index page', js: false do
      visit stocks_path
      expect(page).to have_content('Stock Tracker')
    end

    it 'displays stock information', js: false do
      visit stocks_path
      expect(page).to have_content(stock.name)
    end
  end
end
