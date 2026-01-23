# frozen_string_literal: true

FactoryBot.define do
  factory :spec_comment do
    association :spec_value
    content { Faker::Lorem.paragraph }
  end
end
