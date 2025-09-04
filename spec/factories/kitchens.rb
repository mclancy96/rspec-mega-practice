FactoryBot.define do
  factory :kitchen do
    sequence(:name) { |n| "Test Kitchen #{n}" }
    location { '123 Test Street, Test City' }
    capacity { 1000 }
    manager { 'Test Manager' }
  end
end
