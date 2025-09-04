FactoryBot.define do
  factory :user do
    name { 'Test User' }
    sequence(:email) { |n| "user#{n}@example.com" }
    role { 'admin' }

    trait :chef do
      role { 'chef' }
    end

    trait :assistant do
      role { 'assistant' }
    end

    trait :manager do
      role { 'manager' }
    end
  end
end
