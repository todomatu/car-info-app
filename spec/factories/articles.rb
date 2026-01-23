# frozen_string_literal: true

FactoryBot.define do
  factory :article do
    title { Faker::Lorem.sentence }
    url { Faker::Internet.url }
    comment { Faker::Lorem.paragraph }
    location { nil }

    trait :with_location do
      association :location
    end

    trait :with_cars do
      after(:create) do |article|
        create(:article_car, article: article)
      end
    end
  end
end
