# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Location, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:car_locations).dependent(:destroy) }
    it { is_expected.to have_many(:cars).through(:car_locations) }
    it { is_expected.to have_many(:articles).dependent(:nullify) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:latitude) }
    it { is_expected.to validate_presence_of(:longitude) }

    describe 'latitude' do
      it 'is valid with latitude in valid range' do
        location = build(:location, latitude: 35.6762)
        expect(location).to be_valid
      end

      it 'is valid with latitude at minimum (-90)' do
        location = build(:location, latitude: -90)
        expect(location).to be_valid
      end

      it 'is valid with latitude at maximum (90)' do
        location = build(:location, latitude: 90)
        expect(location).to be_valid
      end

      it 'is invalid with latitude below -90' do
        location = build(:location, latitude: -91)
        expect(location).not_to be_valid
      end

      it 'is invalid with latitude above 90' do
        location = build(:location, latitude: 91)
        expect(location).not_to be_valid
      end
    end

    describe 'longitude' do
      it 'is valid with longitude in valid range' do
        location = build(:location, longitude: 139.6503)
        expect(location).to be_valid
      end

      it 'is valid with longitude at minimum (-180)' do
        location = build(:location, longitude: -180)
        expect(location).to be_valid
      end

      it 'is valid with longitude at maximum (180)' do
        location = build(:location, longitude: 180)
        expect(location).to be_valid
      end

      it 'is invalid with longitude below -180' do
        location = build(:location, longitude: -181)
        expect(location).not_to be_valid
      end

      it 'is invalid with longitude above 180' do
        location = build(:location, longitude: 181)
        expect(location).not_to be_valid
      end
    end
  end

  describe 'scopes' do
    describe '.recent' do
      it 'returns locations ordered by created_at desc' do
        old_location = create(:location, created_at: 1.day.ago)
        new_location = create(:location, created_at: 1.hour.ago)

        expect(Location.recent.first).to eq(new_location)
        expect(Location.recent.last).to eq(old_location)
      end
    end
  end
end
