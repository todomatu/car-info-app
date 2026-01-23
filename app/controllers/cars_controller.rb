class CarsController < ApplicationController
  before_action :set_car, only: %i[ show edit update destroy fetch_specs ]

  # GET /cars
  def index
    @cars = Car.recent.page(params[:page])
  end

  # GET /cars/1
  def show
  end

  # GET /cars/new
  def new
    @car = Car.new
    build_default_grade_with_specs(@car)
  end

  # GET /cars/1/edit
  def edit
    # 既存車にデフォルトグレードがなければ作成
    @car.ensure_default_grade unless @car.has_default_grade?

    # セッションからAI取得スペックがあれば復元
    if session[:fetched_specs].present?
      @fetched_specs = session[:fetched_specs]
      @fetched_specs_source = session.delete(:fetched_specs_source)
      session.delete(:fetched_specs)
    end
  end

  # POST /cars
  def create
    @car = Car.new(car_params)

    if @car.save
      redirect_to edit_car_path(@car), notice: t('cars.messages.created')
    else
      build_default_grade_with_specs(@car) if @car.grades.empty?
      render :new, status: :unprocessable_content
    end
  end

  # PATCH/PUT /cars/1
  def update
    if @car.update(car_params)
      redirect_to @car, notice: t('cars.messages.updated'), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /cars/1
  def destroy
    @car.destroy!
    redirect_to cars_path, notice: t('cars.messages.deleted'), status: :see_other
  end

  # POST /cars/1/fetch_specs
  def fetch_specs
    service = SpecSearchService.new(
      car_name: @car.name,
      maker: @car.maker
    )

    service.find_best_match

    if service.found?
      session[:fetched_specs] = service.result[:specs]
      session[:fetched_specs_source] = service.result[:source]
      redirect_to edit_car_path(@car), notice: service.success_message, status: :see_other
    else
      redirect_to edit_car_path(@car), alert: service.not_found_message, status: :see_other
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_car
      @car = Car.find(params.expect(:id))
    end

    # デフォルトグレードとスペック値をビルド
    def build_default_grade_with_specs(car)
      grade = car.grades.build(is_base_grade: true)
      SpecValue::SPEC_KEYS.each do |key|
        grade.spec_values.build(spec_key: key)
      end
    end

    # Only allow a list of trusted parameters through.
    def car_params
      params.require(:car).permit(
        :name, :maker, :year, :body_type,
        :quick_note, :detailed_note, :reference_url, :rating,
        images: [],
        grades_attributes: [
          :id, :name, :model_code, :is_base_grade, :_destroy,
          spec_values_attributes: [
            :id, :spec_key, :spec_value, :_destroy
          ]
        ]
      )
    end
end
