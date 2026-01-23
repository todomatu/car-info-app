# frozen_string_literal: true

FactoryBot.define do
  factory :car do
    name { Faker::Vehicle.model }
    maker { Faker::Vehicle.manufacture }
    year { rand(2000..2024) }
    body_type { Car::BODY_TYPES.sample }
    quick_note { Faker::Lorem.sentence }
    detailed_note { Faker::Lorem.paragraph }
    reference_url { Faker::Internet.url }
    rating { rand(1..5) }

    trait :without_rating do
      rating { nil }
    end

    trait :with_grades do
      after(:create) do |car|
        create(:grade, :base_grade, car: car)
        create(:grade, car: car)
      end
    end
  end
end
