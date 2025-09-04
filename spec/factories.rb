FactoryBot.define do
  factory :user do
    name { "Test User" }
    sequence(:email) { |n| "user#{n}@example.com" }
    role { "admin" }

    trait :chef do
      role { "chef" }
    end

    trait :assistant do
      role { "assistant" }
    end

    trait :manager do
      role { "manager" }
    end
  end

  factory :stock do
    name { "Test Chicken Stock" }
    stock_type { "chicken" }
    description { "A delicious test stock for all your testing needs." }
    quantity { 50 }
    unit { "liters" }
    association :created_by, factory: :user

    trait :low_stock do
      quantity { 5 }
    end

    trait :beef do
      name { "Test Beef Stock" }
      stock_type { "beef" }
    end

    trait :vegetable do
      name { "Test Vegetable Stock" }
      stock_type { "vegetable" }
    end
  end

  factory :kitchen do
    name { "Test Kitchen" }
    location { "123 Test Street, Test City" }
    capacity { 1000 }
    manager { "Test Manager" }
  end

  factory :ingredient do
    name { "Test Ingredient" }
    category { "vegetable" }
    unit { "pieces" }
  end

  factory :recipe do
    name { "Test Recipe" }
    instructions { "Test instructions for making delicious stock." }
    prep_time { 30 }
    cook_time { 180 }
    difficulty { "medium" }
    association :stock
  end

  factory :review do
    rating { 5 }
    comment { "This stock is absolutely amazing! Perfect for my recipes." }
    reviewer_name { "Test Reviewer" }
    association :stock
  end

  factory :stock_batch do
    sequence(:batch_number) { |n| "BATCH-TEST-#{n}" }
    production_date { 1.week.ago.to_date }
    expiration_date { 1.month.from_now.to_date }
    quantity { 25 }
    association :stock
    association :kitchen
  end

  factory :recipe_ingredient do
    quantity { 2.5 }
    association :recipe
    association :ingredient
  end
end
