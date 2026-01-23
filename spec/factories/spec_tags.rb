# frozen_string_literal: true

FactoryBot.define do
  factory :spec_tag do
    association :spec_value
    tag_type { SpecTag::TAG_TYPES.sample }
    source_url { Faker::Internet.url }

    SpecTag::TAG_TYPES.each do |type|
      trait type.to_sym do
        tag_type { type }
      end
    end
  end
end
