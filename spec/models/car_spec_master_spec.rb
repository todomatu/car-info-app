# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CarSpecMaster, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:maker) }
    it { is_expected.to validate_presence_of(:model_year_start) }
  end

  describe 'scopes' do
    describe '.current_models' do
      it 'returns models without model_year_end' do
        current = create(:car_spec_master, :current_model)
        discontinued = create(:car_spec_master, :discontinued)

        expect(CarSpecMaster.current_models).to include(current)
        expect(CarSpecMaster.current_models).not_to include(discontinued)
      end
    end

    describe '.discontinued' do
      it 'returns models with model_year_end' do
        current = create(:car_spec_master, :current_model)
        discontinued = create(:car_spec_master, :discontinued)

        expect(CarSpecMaster.discontinued).to include(discontinued)
        expect(CarSpecMaster.discontinued).not_to include(current)
      end
    end

    describe '.classic' do
      it 'returns models with model_year_start more than 10 years ago' do
        classic = create(:car_spec_master, model_year_start: Time.current.year - 15)
        recent = create(:car_spec_master, model_year_start: Time.current.year - 5)

        expect(CarSpecMaster.classic).to include(classic)
        expect(CarSpecMaster.classic).not_to include(recent)
      end
    end

    describe '.search_by_name' do
      it 'returns models matching name' do
        prius = create(:car_spec_master, name: 'Prius', maker: 'Toyota')
        civic = create(:car_spec_master, name: 'Civic', maker: 'Honda')

        expect(CarSpecMaster.search_by_name('Prius')).to include(prius)
        expect(CarSpecMaster.search_by_name('Prius')).not_to include(civic)
      end

      it 'returns models matching maker' do
        toyota1 = create(:car_spec_master, name: 'Prius', maker: 'Toyota')
        toyota2 = create(:car_spec_master, name: 'Corolla', maker: 'Toyota')
        honda = create(:car_spec_master, name: 'Civic', maker: 'Honda')

        result = CarSpecMaster.search_by_name('Toyota')
        expect(result).to include(toyota1, toyota2)
        expect(result).not_to include(honda)
      end

      it 'performs partial matching' do
        prius = create(:car_spec_master, name: 'Prius Prime', maker: 'Toyota')

        expect(CarSpecMaster.search_by_name('Priu')).to include(prius)
      end
    end

    describe '.newest_first' do
      it 'returns models ordered by model_year_start desc' do
        old = create(:car_spec_master, model_year_start: 2010)
        new = create(:car_spec_master, model_year_start: 2023)

        expect(CarSpecMaster.newest_first.first).to eq(new)
        expect(CarSpecMaster.newest_first.last).to eq(old)
      end
    end

    describe '.oldest_first' do
      it 'returns models ordered by model_year_start asc' do
        old = create(:car_spec_master, model_year_start: 2010)
        new = create(:car_spec_master, model_year_start: 2023)

        expect(CarSpecMaster.oldest_first.first).to eq(old)
        expect(CarSpecMaster.oldest_first.last).to eq(new)
      end
    end
  end

  describe 'instance methods' do
    describe '#current_model?' do
      it 'returns true when model_year_end is nil' do
        car = build(:car_spec_master, model_year_end: nil)
        expect(car.current_model?).to be true
      end

      it 'returns false when model_year_end is set' do
        car = build(:car_spec_master, model_year_end: 2020)
        expect(car.current_model?).to be false
      end
    end

    describe '#display_years' do
      it 'returns year range with 現行 for current models' do
        car = build(:car_spec_master, model_year_start: 2020, model_year_end: nil)
        expect(car.display_years).to eq('2020-現行')
      end

      it 'returns year range for discontinued models' do
        car = build(:car_spec_master, model_year_start: 2015, model_year_end: 2020)
        expect(car.display_years).to eq('2015-2020')
      end
    end
  end
end
