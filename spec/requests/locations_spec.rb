# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Locations', type: :request do
  describe 'GET /locations' do
    it 'returns http success' do
      get locations_path
      expect(response).to have_http_status(:success)
    end

    it 'displays locations' do
      location = create(:location, name: 'Test Location')
      get locations_path
      expect(response.body).to include('Test Location')
    end

    context 'with car filter' do
      it 'filters locations by car' do
        car = create(:car)
        location1 = create(:location, name: 'Linked Location')
        location2 = create(:location, name: 'Other Location')
        create(:car_location, car: car, location: location1)

        get locations_path, params: { car_id: car.id }
        expect(response.body).to include('Linked Location')
        expect(response.body).not_to include('Other Location')
      end
    end
  end

  describe 'GET /locations/:id' do
    it 'returns http success' do
      location = create(:location)
      get location_path(location)
      expect(response).to have_http_status(:success)
    end

    it 'displays associated articles' do
      location = create(:location)
      article = create(:article, title: 'Location Article', location: location)

      get location_path(location)
      expect(response.body).to include('Location Article')
    end
  end

  describe 'GET /locations/new' do
    it 'returns http success' do
      get new_location_path
      expect(response).to have_http_status(:success)
    end

    it 'accepts lat/lng params from map click' do
      get new_location_path, params: { lat: 35.6762, lng: 139.6503 }
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET /locations/:id/edit' do
    it 'returns http success' do
      location = create(:location)
      get edit_location_path(location)
      expect(response).to have_http_status(:success)
    end
  end

  describe 'POST /locations' do
    context 'with valid parameters' do
      let(:valid_params) do
        {
          location: {
            name: 'New Location',
            latitude: 35.6762,
            longitude: 139.6503,
            description: 'Test description'
          }
        }
      end

      it 'creates a new location' do
        expect {
          post locations_path, params: valid_params
        }.to change(Location, :count).by(1)
      end

      it 'redirects to the location' do
        post locations_path, params: valid_params
        expect(response).to redirect_to(Location.last)
      end
    end

    context 'with invalid parameters' do
      let(:invalid_params) do
        { location: { name: '', latitude: nil, longitude: nil } }
      end

      it 'does not create a new location' do
        expect {
          post locations_path, params: invalid_params
        }.not_to change(Location, :count)
      end

      it 'returns unprocessable entity status' do
        post locations_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'with invalid coordinates' do
      it 'does not create with latitude out of range' do
        expect {
          post locations_path, params: { location: { name: 'Test', latitude: 100, longitude: 0 } }
        }.not_to change(Location, :count)
      end

      it 'does not create with longitude out of range' do
        expect {
          post locations_path, params: { location: { name: 'Test', latitude: 0, longitude: 200 } }
        }.not_to change(Location, :count)
      end
    end
  end

  describe 'PATCH /locations/:id' do
    let(:location) { create(:location, name: 'Old Name') }

    context 'with valid parameters' do
      it 'updates the location' do
        patch location_path(location), params: { location: { name: 'New Name' } }
        expect(location.reload.name).to eq('New Name')
      end

      it 'redirects to the location' do
        patch location_path(location), params: { location: { name: 'New Name' } }
        expect(response).to redirect_to(location)
      end
    end

    context 'with invalid parameters' do
      it 'does not update the location' do
        patch location_path(location), params: { location: { name: '' } }
        expect(location.reload.name).to eq('Old Name')
      end

      it 'returns unprocessable entity status' do
        patch location_path(location), params: { location: { name: '' } }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'DELETE /locations/:id' do
    it 'destroys the location' do
      location = create(:location)
      expect {
        delete location_path(location)
      }.to change(Location, :count).by(-1)
    end

    it 'redirects to locations index' do
      location = create(:location)
      delete location_path(location)
      expect(response).to redirect_to(locations_url)
    end

    it 'nullifies associated articles' do
      location = create(:location)
      article = create(:article, location: location)

      delete location_path(location)
      expect(article.reload.location_id).to be_nil
    end
  end
end
