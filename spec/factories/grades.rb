# frozen_string_literal: true

FactoryBot.define do
  factory :grade do
    association :car
    name { "#{Faker::Vehicle.style} #{['G', 'S', 'X', 'Z'].sample}" }
    model_code { "#{('A'..'Z').to_a.sample(3).join}-#{rand(100..999)}" }
    is_base_grade { false }

    trait :base_grade do
      name { nil }
      is_base_grade { true }
    end

    trait :with_spec_values do
      after(:create) do |grade|
        SpecValue::SPEC_KEYS.each do |key|
          create(:spec_value, grade: grade, spec_key: key)
        end
      end
    end
  end
end
