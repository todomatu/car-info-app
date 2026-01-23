# frozen_string_literal: true

FactoryBot.define do
  factory :article_car do
    association :article
    association :car
  end
end
