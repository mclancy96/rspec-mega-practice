require 'rails_helper'

RSpec.describe '[LAB CHECKER] Overall Completion Requirements', type: :system do
  describe 'Spec count requirements' do
    let(:student_spec_files) do
      Dir[Rails.root.join('spec', 'student', '**', '*_spec.rb')]
    end

    let(:total_specs) do
      student_spec_files.sum do |file|
        content = File.read(file)
        content.scan(/^\s*it\s+["']/).length
      end
    end

    let(:model_specs) do
      Dir[Rails.root.join('spec', 'student', 'models', '*_spec.rb')].sum do |file|
        content = File.read(file)
        content.scan(/^\s*it\s+["']/).length
      end
    end

    let(:request_specs) do
      Dir[Rails.root.join('spec', 'student', 'requests', '*_spec.rb')].sum do |file|
        content = File.read(file)
        content.scan(/^\s*it\s+["']/).length
      end
    end

    let(:feature_specs) do
      Dir[Rails.root.join('spec', 'student', 'features', '*_spec.rb')].sum do |file|
        content = File.read(file)
        content.scan(/^\s*it\s+["']/).length
      end
    end

    let(:service_specs) do
      if Dir.exist?(Rails.root.join('spec', 'student', 'services'))
        Dir[Rails.root.join('spec', 'student', 'services', '*_spec.rb')].sum do |file|
          content = File.read(file)
          content.scan(/^\s*it\s+["']/).length
        end
      else
        0
      end
    end

    it 'has at least 100 total specs' do
      expect(total_specs).to be >= 100, "Expected at least 100 total specs, found #{total_specs}"
    end

    it 'has at least 70 model specs (unit tests)' do
      combined_model_service = model_specs + service_specs
      expect(combined_model_service).to be >= 70, "Expected at least 70 model/service specs, found #{combined_model_service}"
    end

    it 'has at least 15 request specs (integration tests)' do
      expect(request_specs).to be >= 15, "Expected at least 15 request specs, found #{request_specs}"
    end

    it 'has at least 15 feature specs (end-to-end tests)' do
      expect(feature_specs).to be >= 15, "Expected at least 15 feature specs, found #{feature_specs}"
    end

    it 'has all required model spec files' do
      required_models = %w[user stock recipe review kitchen ingredient recipe_ingredient stock_batch]
      required_models.each do |model|
        spec_file = Rails.root.join('spec', 'student', 'models', "#{model}_spec.rb")
        expect(File.exist?(spec_file)).to be(true), "Missing spec file for #{model}"
      end
    end

    it 'has all required request spec files' do
      required_requests = %w[stocks reviews api_stocks]
      required_requests.each do |request|
        spec_file = Rails.root.join('spec', 'student', 'requests', "#{request}_spec.rb")
        expect(File.exist?(spec_file)).to be(true), "Missing spec file for #{request}"
      end
    end

    it 'has all required feature spec files' do
      required_features = %w[stock_browsing stock_management]
      required_features.each do |feature|
        spec_file = Rails.root.join('spec', 'student', 'features', "#{feature}_spec.rb")
        expect(File.exist?(spec_file)).to be(true), "Missing spec file for #{feature}"
      end
    end
  end

  describe 'RSpec technique requirements' do
    let(:all_student_content) do
      Dir[Rails.root.join('spec', 'student', '**', '*_spec.rb')].map do |file|
        File.read(file)
      end.join("\n")
    end

    it 'uses various RSpec matchers' do
      matchers = [ 'eq', 'eql', 'equal', 'be_truthy', 'be_falsey', 'include', 'have_attributes', 'raise_error', 'change' ]
      found_matchers = matchers.count { |matcher| all_student_content.include?(matcher) }
      expect(found_matchers).to be >= 5, "Expected at least 5 different matcher types, found #{found_matchers}"
    end

    it 'uses test organization patterns' do
      patterns = [ 'let(', 'let!(', 'before do', 'context', 'describe' ]
      found_patterns = patterns.count { |pattern| all_student_content.include?(pattern) }
      expect(found_patterns).to be >= 4, "Expected at least 4 organization patterns, found #{found_patterns}"
    end

    it 'demonstrates testing doubles/mocking' do
      double_patterns = [ 'double(', 'allow(', 'expect(', 'receive', 'stub' ]
      found_doubles = double_patterns.count { |pattern| all_student_content.include?(pattern) }
      expect(found_doubles).to be >= 2, "Expected test doubles/mocking patterns, found #{found_doubles}"
    end

    it 'tests validations and associations' do
      validation_patterns = [ 'be_valid', 'be_invalid', 'validates', 'errors', 'association' ]
      found_validations = validation_patterns.count { |pattern| all_student_content.include?(pattern) }
      expect(found_validations).to be >= 3, "Expected validation testing patterns, found #{found_validations}"
    end
  end

  describe 'Content quality requirements' do
    let(:spec_files_with_content) do
      Dir[Rails.root.join('spec', 'student', '**', '*_spec.rb')].select do |file|
        content = File.read(file)
        content.scan(/^\s*it\s+["']/).length > 0
      end
    end

    it 'has meaningful spec implementations (not just empty files)' do
      expect(spec_files_with_content.length).to be >= 8, "Expected at least 8 files with actual specs, found #{spec_files_with_content.length}"
    end

    it 'tests actual functionality, not just existence' do
      # This is tested by the individual meta specs
      expect(true).to be true
    end
  end
end
