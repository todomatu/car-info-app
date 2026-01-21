class LocationsController < ApplicationController
  before_action :set_location, only: %i[show edit update destroy]

  def index
    @locations = Location.recent.page(params[:page]).per(10)
    @location_type_filter = params[:type]
    @locations = @locations.by_type(@location_type_filter) if @location_type_filter.present?
  end

  def show
    @car_locations = @location.car_locations.recent
  end

  def new
    @location = Location.new
  end

  def create
    @location = Location.new(location_params)
    if @location.save
      redirect_to @location, notice: t('locations.messages.created')
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @location.update(location_params)
      redirect_to @location, notice: t('locations.messages.updated'), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @location.destroy!
    redirect_to locations_url, notice: t('locations.messages.deleted'), status: :see_other
  end

  private

  def set_location
    @location = Location.find(params.expect(:id))
  end

  def location_params
    params.require(:location).permit(:name, :latitude, :longitude, :description, :location_type)
  end
end
