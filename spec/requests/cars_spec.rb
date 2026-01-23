# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Cars', type: :request do
  describe 'GET /cars' do
    it 'returns http success' do
      get cars_path
      expect(response).to have_http_status(:success)
    end

    it 'displays cars' do
      car = create(:car, name: 'Test Car')
      get cars_path
      expect(response.body).to include('Test Car')
    end
  end

  describe 'GET /cars/:id' do
    it 'returns http success' do
      car = create(:car)
      get car_path(car)
      expect(response).to have_http_status(:success)
    end

    it 'displays the car details' do
      car = create(:car, name: 'Specific Car', maker: 'Test Maker')
      get car_path(car)
      expect(response.body).to include('Specific Car')
    end
  end

  describe 'GET /cars/new' do
    it 'returns http success' do
      get new_car_path
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET /cars/:id/edit' do
    it 'returns http success' do
      car = create(:car)
      get edit_car_path(car)
      expect(response).to have_http_status(:success)
    end
  end

  describe 'POST /cars' do
    context 'with valid parameters' do
      let(:valid_params) do
        { car: { name: 'New Car', maker: 'Test Maker', year: 2023 } }
      end

      it 'creates a new car' do
        expect {
          post cars_path, params: valid_params
        }.to change(Car, :count).by(1)
      end

      it 'redirects to edit page' do
        post cars_path, params: valid_params
        expect(response).to redirect_to(edit_car_path(Car.last))
      end

      it 'creates a default grade' do
        post cars_path, params: valid_params
        expect(Car.last.grades.count).to eq(1)
        expect(Car.last.grades.first.is_base_grade).to be true
      end
    end

    context 'with invalid parameters' do
      let(:invalid_params) do
        { car: { name: '', maker: 'Test Maker' } }
      end

      it 'does not create a new car' do
        expect {
          post cars_path, params: invalid_params
        }.not_to change(Car, :count)
      end

      it 'returns unprocessable entity status' do
        post cars_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'PATCH /cars/:id' do
    let(:car) { create(:car, name: 'Old Name') }

    context 'with valid parameters' do
      it 'updates the car' do
        patch car_path(car), params: { car: { name: 'New Name' } }
        expect(car.reload.name).to eq('New Name')
      end

      it 'redirects to the car' do
        patch car_path(car), params: { car: { name: 'New Name' } }
        expect(response).to redirect_to(car)
      end
    end

    context 'with invalid parameters' do
      it 'does not update the car' do
        patch car_path(car), params: { car: { name: '' } }
        expect(car.reload.name).to eq('Old Name')
      end

      it 'returns unprocessable entity status' do
        patch car_path(car), params: { car: { name: '' } }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'DELETE /cars/:id' do
    it 'destroys the car' do
      car = create(:car)
      expect {
        delete car_path(car)
      }.to change(Car, :count).by(-1)
    end

    it 'redirects to cars index' do
      car = create(:car)
      delete car_path(car)
      expect(response).to redirect_to(cars_path)
    end

    it 'destroys associated grades' do
      car = create(:car)
      grade = create(:grade, car: car, name: 'Sport')

      expect {
        delete car_path(car)
      }.to change(Grade, :count).by(-2) # default grade + additional grade
    end
  end
end
