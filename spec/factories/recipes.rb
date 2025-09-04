FactoryBot.define do
  factory :recipe do
    sequence(:name) { |n| "Test Recipe #{n}" }
    instructions { 'A delicious test recipe with detailed instructions for cooking' }
    prep_time { 30 }
    cook_time { 45 }
    preparation_time { 30 }
    cooking_time { 45 }
    difficulty { 'medium' }

    association :stock
  end
end
