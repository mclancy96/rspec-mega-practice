require 'rails_helper'

RSpec.describe '[LAB CHECKER] API Stocks Controller Request Spec Requirements', type: :request do
  let(:student_spec_file) { Rails.root.join('spec', 'student', 'requests', 'api_stocks_spec.rb') }
  let(:student_spec_content) { File.read(student_spec_file) }

  it 'exists and has basic structure' do
    expect(File.exist?(student_spec_file)).to be true
    expect(student_spec_content).to match(/describe.*api|describe.*API/)
  end

  it 'tests JSON responses' do
    patterns = [ /json/, /JSON/, /content_type.*json/ ]
    expect(patterns.any? { |p| student_spec_content.match(p) }).to be true
  end

  it 'tests API endpoints' do
    expect(student_spec_content).to match(/\/api\/v1/)
  end

  it 'tests statistics endpoint' do
    expect(student_spec_content).to match(/statistics/)
  end

  it 'has at least 4 test cases' do
    it_count = student_spec_content.scan(/^\s*it\s+["']/).length
    expect(it_count).to be >= 4
  end

  it 'tests response structure' do
    expect(student_spec_content).to match(/parsed_response|response\.body|JSON\.parse/)
  end
end
