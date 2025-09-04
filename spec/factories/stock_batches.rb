FactoryBot.define do
  factory :stock_batch do
    sequence(:batch_number) { |n| "BATCH-TEST-#{n}" }
    production_date { 1.week.ago.to_date }
    expiration_date { 1.month.from_now.to_date }
    quantity { 25 }
    association :stock
    association :kitchen
  end
end
