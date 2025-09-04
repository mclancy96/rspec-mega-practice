require 'rails_helper'

RSpec.describe '[LAB CHECKER] Review Model Spec Requirements', type: :model do
  let(:student_spec_file) { Rails.root.join('spec', 'student', 'models', 'review_spec.rb') }
  let(:student_spec_content) { File.read(student_spec_file) }

  it 'exists and has basic structure' do
    expect(File.exist?(student_spec_file)).to be true
    expect(student_spec_content).to match(/describe Review/)
  end

  it 'has validation specs' do
    patterns = [ /validates.*rating/, /validates.*comment/, /validates.*reviewer_name/ ]
    patterns.each { |p| expect(student_spec_content).to match(p) }
  end

  it 'has method specs' do
    patterns = [ /positive\?/, /negative\?/, /neutral\?/, /short_comment/ ]
    patterns.each { |p| expect(student_spec_content).to match(p) }
  end

  it 'has at least 8 test cases' do
    it_count = student_spec_content.scan(/^\s*it\s+["']/).length
    expect(it_count).to be >= 8
  end

  it 'tests rating inclusion validation' do
    expect(student_spec_content).to match(/rating.*1.*5|1..5/)
  end
end
