FactoryBot.define do
  factory :stock do
    sequence(:name) { |n| "Test Stock #{n}" }
    stock_type { 'chicken' }
    description { 'A delicious test stock for all your testing needs.' }
    quantity { 50 }
    unit { 'liters' }
    cost_per_unit { 5.50 }
    association :created_by, factory: :user

    trait :low_stock do
      quantity { 5 }
    end

    trait :beef do
      sequence(:name) { |n| "Test Beef Stock #{n}" }
      stock_type { 'beef' }
    end

    trait :vegetable do
      sequence(:name) { |n| "Test Vegetable Stock #{n}" }
      stock_type { 'vegetable' }
    end
  end
end
