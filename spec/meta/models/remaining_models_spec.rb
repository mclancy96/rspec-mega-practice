require 'rails_helper'

%w[ingredient kitchen recipe_ingredient].each do |model_name|
  RSpec.describe "[LAB CHECKER] #{model_name.camelize} Model Spec Requirements", type: :model do
    let(:student_spec_file) { Rails.root.join('spec', 'student', 'models', "#{model_name}_spec.rb") }
    let(:student_spec_content) { File.read(student_spec_file) }

    it 'exists and has basic structure' do
      expect(File.exist?(student_spec_file)).to be true
      expect(student_spec_content).to match(/describe #{model_name.camelize}/)
    end

    it 'has validation specs' do
      expect(student_spec_content).to match(/validates/)
    end

    it 'has association specs if applicable' do
      case model_name
      when 'ingredient'
        expect(student_spec_content).to match(/has_many.*recipes/)
      when 'kitchen'
        expect(student_spec_content).to match(/has_many.*stock_batches/)
      when 'recipe_ingredient'
        expect(student_spec_content).to match(/belongs_to.*recipe.*ingredient/)
      end
    end

    it 'has at least 6 test cases' do
      it_count = student_spec_content.scan(/^\s*it\s+["']/).length
      expect(it_count).to be >= 6
    end

    it 'tests instance methods' do
      case model_name
      when 'ingredient'
        expect(student_spec_content).to match(/recipe_count|popular\?/)
      when 'kitchen'
        expect(student_spec_content).to match(/total_stock_quantity|over_capacity\?/)
      when 'recipe_ingredient'
        expect(student_spec_content).to match(/display_quantity|large_quantity\?/)
      end
    end
  end
end
