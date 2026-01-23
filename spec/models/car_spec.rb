# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Car, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:grades).dependent(:destroy) }
    it { is_expected.to have_many(:spec_values).through(:grades) }
    it { is_expected.to have_many(:article_cars).dependent(:destroy) }
    it { is_expected.to have_many(:articles).through(:article_cars) }
    it { is_expected.to have_many(:car_locations).dependent(:destroy) }
    it { is_expected.to have_many(:locations).through(:car_locations) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }

    describe 'rating' do
      it { is_expected.to validate_numericality_of(:rating).is_in(1..5).allow_nil }

      it 'is valid with rating nil' do
        car = build(:car, rating: nil)
        expect(car).to be_valid
      end

      it 'is invalid with rating 0' do
        car = build(:car, rating: 0)
        expect(car).not_to be_valid
      end

      it 'is invalid with rating 6' do
        car = build(:car, rating: 6)
        expect(car).not_to be_valid
      end
    end

    describe 'year' do
      it { is_expected.to validate_numericality_of(:year).is_greater_than(1900).is_less_than_or_equal_to(2030).allow_nil }

      it 'is valid with year nil' do
        car = build(:car, year: nil)
        expect(car).to be_valid
      end

      it 'is invalid with year 1900' do
        car = build(:car, year: 1900)
        expect(car).not_to be_valid
      end

      it 'is invalid with year 2031' do
        car = build(:car, year: 2031)
        expect(car).not_to be_valid
      end
    end
  end

  describe 'callbacks' do
    describe 'after_create' do
      it 'creates a default grade automatically' do
        car = create(:car)
        expect(car.grades.count).to eq(1)
        expect(car.grades.first.is_base_grade).to be true
      end
    end
  end

  describe 'scopes' do
    describe '.recent' do
      it 'returns cars ordered by updated_at desc' do
        old_car = create(:car, updated_at: 1.day.ago)
        new_car = create(:car, updated_at: 1.hour.ago)

        expect(Car.recent.first).to eq(new_car)
        expect(Car.recent.last).to eq(old_car)
      end
    end

    describe '.by_maker' do
      it 'returns cars filtered by maker' do
        toyota = create(:car, maker: 'Toyota')
        honda = create(:car, maker: 'Honda')

        expect(Car.by_maker('Toyota')).to include(toyota)
        expect(Car.by_maker('Toyota')).not_to include(honda)
      end
    end
  end

  describe 'instance methods' do
    describe '#default_grade' do
      it 'returns the base grade' do
        car = create(:car)
        expect(car.default_grade).to eq(car.grades.find_by(is_base_grade: true))
      end

      it 'returns nil when no base grade exists' do
        car = build(:car)
        car.save(validate: false)
        car.grades.destroy_all

        expect(car.default_grade).to be_nil
      end
    end

    describe '#has_default_grade?' do
      it 'returns true when base grade exists' do
        car = create(:car)
        expect(car.has_default_grade?).to be true
      end

      it 'returns false when no base grade exists' do
        car = build(:car)
        car.save(validate: false)
        car.grades.destroy_all

        expect(car.has_default_grade?).to be false
      end
    end

    describe '#ensure_default_grade' do
      it 'returns existing default grade if present' do
        car = create(:car)
        existing_grade = car.default_grade

        expect(car.ensure_default_grade).to eq(existing_grade)
      end

      it 'creates a default grade if none exists' do
        car = build(:car)
        car.save(validate: false)
        car.grades.destroy_all

        expect { car.ensure_default_grade }.to change { car.grades.count }.by(1)
        expect(car.default_grade).not_to be_nil
      end
    end
  end

  describe 'constants' do
    it 'has BODY_TYPES defined' do
      expect(Car::BODY_TYPES).to include('セダン', 'SUV', 'ハッチバック')
    end

    it 'has DRIVE_SYSTEMS defined' do
      expect(Car::DRIVE_SYSTEMS).to include('FF', 'FR', '4WD')
    end

    it 'has FUEL_TYPES defined' do
      expect(Car::FUEL_TYPES).to include('ガソリン', 'ハイブリッド', 'EV')
    end

    it 'has SAFETY_FEATURES defined' do
      expect(Car::SAFETY_FEATURES).to include('ABS', 'エアバッグ', '自動ブレーキ')
    end
  end
end
