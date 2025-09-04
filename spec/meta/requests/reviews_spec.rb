require 'rails_helper'

RSpec.describe '[LAB CHECKER] Reviews Controller Request Spec Requirements', type: :request do
  let(:student_spec_file) { Rails.root.join('spec', 'student', 'requests', 'reviews_spec.rb') }
  let(:student_spec_content) { File.read(student_spec_file) }

  it 'exists and has basic structure' do
    expect(File.exist?(student_spec_file)).to be true
    expect(student_spec_content).to match(/describe.*reviews|describe.*Reviews/)
  end

  it 'tests nested routes under stocks' do
    expect(student_spec_content).to match(/stock.*review|\/stocks\/.*\/reviews/)
  end

  it 'tests response status codes' do
    expect(student_spec_content).to match(/have_http_status|response.*status/)
  end

  it 'has at least 5 test cases' do
    it_count = student_spec_content.scan(/^\s*it\s+["']/).length
    expect(it_count).to be >= 5
  end

  it 'tests review creation' do
    expect(student_spec_content).to match(/post.*review|create.*review/)
  end
end
