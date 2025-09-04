FactoryBot.define do
  factory :ingredient do
    sequence(:name) { |n| "Test Ingredient #{n}" }
    category { 'vegetable' }
    unit { 'pieces' }
  end
end
