FactoryBot.define do
  factory :recipe_ingredient do
    quantity { 2.5 }
    association :recipe
    association :ingredient
  end
end
