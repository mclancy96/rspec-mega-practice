require 'rails_helper'

RSpec.describe '[LAB CHECKER] Service Classes Spec Requirements', type: :service do
  %w[stock_calculator recipe_analyzer kitchen_manager].each do |service_name|
    describe "#{service_name.camelize} service spec" do
      let(:student_spec_file) { Rails.root.join('spec', 'student', 'services', "#{service_name}_spec.rb") }
      let(:student_spec_content) { File.read(student_spec_file) }

      it 'exists in the correct location' do
        expect(File.exist?(student_spec_file)).to be true
      end

      it 'contains a describe block for the service class' do
        expect(student_spec_content).to match(/describe #{service_name.camelize}/)
      end

      it 'has at least 8 individual test cases' do
        it_count = student_spec_content.scan(/^\s*it\s+["']/).length
        expect(it_count).to be >= 8, "Expected at least 8 'it' blocks for #{service_name}, found #{it_count}"
      end

      it 'tests calculations and business logic' do
        expect(student_spec_content).to match(/expect.*to.*eq|be|have/)
      end

      it 'tests edge cases' do
        expect(student_spec_content).to match(/zero|nil|empty|edge|boundary/)
      end

      case service_name
      when 'stock_calculator'
        it 'tests mathematical calculations' do
          methods = [ 'days_of_supply', 'reorder_point', 'cost_per_unit' ]
          expect(methods.any? { |method| student_spec_content.include?(method) }).to be true
        end

        it 'tests division by zero scenarios' do
          expect(student_spec_content).to match(/zero|0/)
        end

      when 'recipe_analyzer'
        it 'tests complexity scoring' do
          expect(student_spec_content).to match(/complexity_score|time_category/)
        end

        it 'tests different difficulty levels' do
          difficulties = [ 'easy', 'medium', 'hard', 'expert' ]
          expect(difficulties.any? { |diff| student_spec_content.include?(diff) }).to be true
        end

      when 'kitchen_manager'
        it 'tests capacity calculations' do
          methods = [ 'utilization_percentage', 'can_accommodate', 'space_available' ]
          expect(methods.any? { |method| student_spec_content.include?(method) }).to be true
        end

        it 'tests efficiency ratings' do
          expect(student_spec_content).to match(/efficiency_rating|requires_attention/)
        end
      end
    end
  end
end
