# frozen_string_literal: true

FactoryBot.define do
  factory :location do
    name { Faker::Address.city }
    description { Faker::Lorem.paragraph }
    latitude { Faker::Address.latitude }
    longitude { Faker::Address.longitude }

    trait :tokyo do
      name { '東京' }
      latitude { 35.6762 }
      longitude { 139.6503 }
    end

    trait :with_cars do
      after(:create) do |location|
        create(:car_location, location: location)
      end
    end
  end
end
