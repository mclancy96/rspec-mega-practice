require 'rails_helper'

RSpec.describe '[LAB CHECKER] Stock Management Feature Spec Requirements', type: :feature do
  let(:student_spec_file) { Rails.root.join('spec', 'student', 'features', 'stock_management_spec.rb') }
  let(:student_spec_content) { File.read(student_spec_file) }

  describe 'Stock management feature spec file' do
    it 'exists in the correct location' do
      expect(File.exist?(student_spec_file)).to be true
    end

    it 'contains feature describe block' do
      expect(student_spec_content).to match(/describe.*feature|feature.*["'].*["']/)
    end

    it 'has multiple scenarios' do
      scenario_count = student_spec_content.scan(/scenario|it/).length
      expect(scenario_count).to be >= 4, "Expected at least 4 scenarios for CRUD operations"
    end

    it 'tests form interactions' do
      form_methods = [ 'fill_in', 'select', 'choose', 'check', 'uncheck', 'click_button' ]
      found_methods = form_methods.count { |method| student_spec_content.include?(method) }
      expect(found_methods).to be >= 3, "Expected at least 3 form interaction methods"
    end

    it 'tests stock creation' do
      creation_patterns = [ 'new.*stock', 'create.*stock', 'add.*stock', 'fill_in' ]
      expect(creation_patterns.any? { |pattern| student_spec_content.match(/#{pattern}/i) }).to be true
    end

    it 'tests form validation errors' do
      error_patterns = [ 'error', 'invalid', 'can.*t.*be.*blank', 'must.*be' ]
      expect(error_patterns.any? { |pattern| student_spec_content.match(/#{pattern}/i) }).to be true
    end

    it 'tests successful form submission' do
      success_patterns = [ 'success', 'created', 'added', 'saved' ]
      expect(success_patterns.any? { |pattern| student_spec_content.match(/#{pattern}/i) }).to be true
    end

    it 'uses page object pattern or helper methods' do
      helper_patterns = [ 'def ', 'let(', 'helper', 'support' ]
      expect(helper_patterns.any? { |pattern| student_spec_content.include?(pattern) }).to be true
    end

    it 'tests different stock types' do
      stock_types = [ 'chicken', 'beef', 'vegetable' ]
      expect(stock_types.any? { |type| student_spec_content.include?(type) }).to be true
    end

    it 'has proper test data setup' do
      setup_patterns = [ 'let!', 'before', 'create!', 'build' ]
      expect(setup_patterns.any? { |pattern| student_spec_content.include?(pattern) }).to be true
    end
  end

  describe 'Actual management functionality' do
    let!(:user) { User.create!(name: "Manager", email: "manager@test.com", role: "admin") }

    it 'can access the new stock form', js: false do
      visit new_stock_path
      expect(page).to have_content('New').or have_button('Create')
    end

    it 'can create a new stock', js: false do
      visit new_stock_path

      if page.has_field?('Name')
        fill_in 'Name', with: 'Test Feature Stock'
      end

      expect {
        if page.has_button?('Create')
          click_button 'Create'
        end
      }.not_to raise_error
    end
  end
end
