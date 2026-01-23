# frozen_string_literal: true

FactoryBot.define do
  factory :spec_value do
    association :grade
    spec_key { SpecValue::SPEC_KEYS.sample }
    spec_value { Faker::Lorem.word }

    trait :with_tags do
      after(:create) do |spec_value|
        create(:spec_tag, spec_value: spec_value)
      end
    end

    trait :with_comments do
      after(:create) do |spec_value|
        create(:spec_comment, spec_value: spec_value)
      end
    end
  end
end
