# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SpecValue, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:grade) }
    it { is_expected.to have_many(:spec_tags).dependent(:destroy) }
    it { is_expected.to have_many(:spec_comments).dependent(:destroy) }
  end

  describe 'validations' do
    let(:car) { create(:car) }
    let(:grade) { car.default_grade }

    describe 'spec_key' do
      it { is_expected.to validate_presence_of(:spec_key) }

      it 'is valid with valid spec_key' do
        spec_value = build(:spec_value, grade: grade, spec_key: 'engine_type')
        expect(spec_value).to be_valid
      end

      it 'is invalid with invalid spec_key' do
        spec_value = build(:spec_value, grade: grade, spec_key: 'invalid_key')
        expect(spec_value).not_to be_valid
      end

      it 'validates inclusion in SPEC_KEYS' do
        SpecValue::SPEC_KEYS.each do |key|
          spec_value = build(:spec_value, grade: grade, spec_key: key)
          expect(spec_value).to be_valid
        end
      end
    end

    describe 'uniqueness' do
      it 'validates uniqueness of spec_key scoped to grade_id' do
        create(:spec_value, grade: grade, spec_key: 'engine_type')
        duplicate = build(:spec_value, grade: grade, spec_key: 'engine_type')

        expect(duplicate).not_to be_valid
      end

      it 'allows same spec_key for different grades' do
        car2 = create(:car)
        grade2 = car2.default_grade

        create(:spec_value, grade: grade, spec_key: 'engine_type')
        spec_value2 = build(:spec_value, grade: grade2, spec_key: 'engine_type')

        expect(spec_value2).to be_valid
      end
    end
  end

  describe 'constants' do
    it 'has SPEC_KEYS defined with expected values' do
      expected_keys = %w[
        frame_type engine_type suspension_type drive_system has_diff_lock
        displacement horsepower fuel_type fuel_efficiency torque_specs
        length_mm width_mm height_mm wheelbase_mm ground_clearance_mm
        brake_type tire_size safety_features
        transmission_type generation
      ]

      expect(SpecValue::SPEC_KEYS).to match_array(expected_keys)
    end
  end

  describe 'instance methods' do
    let(:car) { create(:car) }
    let(:grade) { car.default_grade }
    let(:spec_value) { create(:spec_value, grade: grade, spec_key: 'engine_type') }

    describe '#has_comments?' do
      it 'returns false when no comments exist' do
        expect(spec_value.has_comments?).to be false
      end

      it 'returns true when comments exist' do
        create(:spec_comment, spec_value: spec_value)
        expect(spec_value.has_comments?).to be true
      end
    end

    describe '#has_tags?' do
      it 'returns false when no tags exist' do
        expect(spec_value.has_tags?).to be false
      end

      it 'returns true when tags exist' do
        create(:spec_tag, spec_value: spec_value)
        expect(spec_value.has_tags?).to be true
      end
    end
  end
end
