# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SpecTag, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:spec_value) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:tag_type) }

    it 'validates inclusion of tag_type in TAG_TYPES' do
      car = create(:car)
      grade = car.default_grade
      spec_value = create(:spec_value, grade: grade, spec_key: 'engine_type')

      SpecTag::TAG_TYPES.each do |type|
        spec_tag = build(:spec_tag, spec_value: spec_value, tag_type: type)
        expect(spec_tag).to be_valid
      end
    end

    it 'is invalid with invalid tag_type' do
      car = create(:car)
      grade = car.default_grade
      spec_value = create(:spec_value, grade: grade, spec_key: 'engine_type')
      spec_tag = build(:spec_tag, spec_value: spec_value, tag_type: 'invalid')

      expect(spec_tag).not_to be_valid
    end
  end

  describe 'constants' do
    it 'has TAG_TYPES defined' do
      expected_types = %w[official unofficial article prediction ai_research]
      expect(SpecTag::TAG_TYPES).to match_array(expected_types)
    end

    it 'has TAG_LABELS defined for all types' do
      SpecTag::TAG_TYPES.each do |type|
        expect(SpecTag::TAG_LABELS).to have_key(type)
      end
    end
  end

  describe 'instance methods' do
    describe '#label' do
      it 'returns the Japanese label for each tag type' do
        car = create(:car)
        grade = car.default_grade
        spec_value = create(:spec_value, grade: grade, spec_key: 'engine_type')

        {
          'official' => '公式情報',
          'unofficial' => '非公式情報',
          'article' => '記事情報',
          'prediction' => '予測情報',
          'ai_research' => 'AI調べ'
        }.each do |type, label|
          spec_tag = build(:spec_tag, spec_value: spec_value, tag_type: type)
          expect(spec_tag.label).to eq(label)
        end
      end
    end
  end
end
