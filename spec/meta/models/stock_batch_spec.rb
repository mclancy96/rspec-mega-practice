require 'rails_helper'

RSpec.describe '[LAB CHECKER] StockBatch Model Spec Requirements', type: :model do
  let(:student_spec_file) { Rails.root.join('spec', 'student', 'models', 'stock_batch_spec.rb') }
  let(:student_spec_content) { File.read(student_spec_file) }

  it 'exists and has basic structure' do
    expect(File.exist?(student_spec_file)).to be true
    expect(student_spec_content).to match(/describe StockBatch/)
  end

  it 'has association specs' do
    patterns = [ /belongs_to.*stock/, /belongs_to.*kitchen/ ]
    patterns.each { |p| expect(student_spec_content).to match(p) }
  end

  it 'has validation specs including custom validations' do
    patterns = [ /batch_number/, /production_date/, /expiration_date/, /expiration_after_production/ ]
    patterns.each { |p| expect(student_spec_content).to match(p) }
  end

  it 'has method specs' do
    patterns = [ /expired\?/, /days_until_expiration/, /shelf_life_days/, /expires_soon\?/ ]
    patterns.each { |p| expect(student_spec_content).to match(p) }
  end

  it 'has at least 10 test cases' do
    it_count = student_spec_content.scan(/^\s*it\s+["']/).length
    expect(it_count).to be >= 10
  end

  it 'tests date logic' do
    expect(student_spec_content).to match(/Date|date|expired|expir/)
  end
end
