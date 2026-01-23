# frozen_string_literal: true

FactoryBot.define do
  factory :car_location do
    association :car
    association :location
  end
end
