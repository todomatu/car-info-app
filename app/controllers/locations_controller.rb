class LocationsController < ApplicationController
  before_action :set_location, only: %i[show edit update destroy]

  def index
    @car_filter = params[:car_id]

    # 地図用：全ロケーションデータ（フィルター適用）
    @all_locations = Location.includes(:cars).recent
    if @car_filter.present?
      @all_locations = @all_locations.joins(:car_locations).where(car_locations: { car_id: @car_filter })
    end

    # カードリスト用：ページネーション
    @locations = @all_locations.page(params[:page]).per(10)

    # サイドバー用：車一覧
    @cars = Car.select(:id, :name, :maker).order(:maker, :name)
  end

  def show
    @car_locations = @location.car_locations.includes(:car)
    @articles = @location.articles.recent
  end

  def new
    @location = Location.new
    # 地図クリックからの座標を受け取る
    @location.latitude = params[:lat] if params[:lat].present?
    @location.longitude = params[:lng] if params[:lng].present?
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
    params.require(:location).permit(:name, :latitude, :longitude, :description)
  end
end
