# frozen_string_literal: true

FactoryBot.define do
  factory :car_spec_master do
    name { Faker::Vehicle.model }
    maker { Faker::Vehicle.manufacture }
    model_year_start { rand(2010..2023) }
    model_year_end { nil }
    generation { "第#{rand(1..5)}世代" }
    body_type { Car::BODY_TYPES.sample }
    frame_type { ['モノコック', 'ラダーフレーム'].sample }
    engine_type { ['直列4気筒', 'V型6気筒', '水平対向4気筒'].sample }
    displacement { "#{rand(1000..4000)}cc" }
    horsepower { "#{rand(100..400)}ps" }
    fuel_type { Car::FUEL_TYPES.sample }

    trait :current_model do
      model_year_end { nil }
    end

    trait :discontinued do
      model_year_end { rand(2015..2023) }
    end

    trait :classic do
      model_year_start { rand(1990..2010) }
      model_year_end { rand(2005..2015) }
    end
  end
end
