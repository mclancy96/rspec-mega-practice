FactoryBot.define do
  factory :review do
    rating { 5 }
    comment { 'This stock is absolutely amazing! Perfect for my recipes.' }
    reviewer_name { 'Test Reviewer' }
    association :stock
  end
end
