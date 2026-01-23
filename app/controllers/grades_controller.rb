class GradesController < ApplicationController
  before_action :set_car, only: %i[new create show edit update destroy fetch_specs]
  before_action :set_grade, only: %i[show edit update destroy fetch_specs]
  before_action :prevent_base_grade_deletion, only: [:destroy]

  # GET /cars/1/grades/new
  def new
    @grade = @car.grades.build
    build_spec_values(@grade)
  end

  # GET /cars/1/grades/1
  def show
  end

  # GET /cars/1/grades/1/edit
  def edit
    build_missing_spec_values(@grade)

    # セッションからAI取得スペックがあれば復元
    if session[:fetched_specs].present?
      @fetched_specs = session[:fetched_specs]
      @fetched_specs_source = session.delete(:fetched_specs_source)
      session.delete(:fetched_specs)
    end
  end

  # POST /cars/1/grades
  def create
    @grade = @car.grades.build(grade_params)

    if @grade.save
      redirect_to car_grade_path(@car, @grade), notice: t('grades.messages.created')
    else
      build_missing_spec_values(@grade)
      render :new, status: :unprocessable_content
    end
  end

  # PATCH/PUT /cars/1/grades/1
  def update
    if @grade.update(grade_params)
      redirect_to car_grade_path(@car, @grade), notice: t('grades.messages.updated'), status: :see_other
    else
      build_missing_spec_values(@grade)
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /cars/1/grades/1
  def destroy
    @grade.destroy!
    redirect_to car_path(@car), notice: t('grades.messages.deleted'), status: :see_other
  end

  # POST /cars/1/grades/fetch_specs
  def fetch_specs
    # 現在の車情報から自動検索
    service = SpecSearchService.new(
      car_name: @car.name,
      maker: @car.maker
    )

    service.find_best_match

    if service.found?
      # スペック情報をセッションに保存
      session[:fetched_specs] = service.result[:specs]
      session[:fetched_specs_source] = service.result[:source]  # 'ai_research'

      redirect_to edit_car_grade_path(@car, @grade),
                  notice: service.success_message,
                  status: :see_other
    else
      # 該当なしの場合
      redirect_to edit_car_grade_path(@car, @grade),
                  alert: service.not_found_message,
                  status: :see_other
    end
  end

  private

  def set_car
    @car = Car.find(params.expect(:car_id))
  end

  def set_grade
    @grade = @car.grades.find(params.expect(:id))
  end

  # デフォルトグレードの削除を防止
  def prevent_base_grade_deletion
    if @grade.is_base_grade?
      redirect_to car_path(@car), alert: t('grades.messages.cannot_delete_base'), status: :see_other
    end
  end

  # 新規グレード用のスペック値をビルド
  def build_spec_values(grade)
    SpecValue::SPEC_KEYS.each do |key|
      grade.spec_values.build(spec_key: key)
    end
  end

  # 既存グレードに不足しているスペック値をビルド
  def build_missing_spec_values(grade)
    existing_keys = grade.spec_values.map(&:spec_key)
    SpecValue::SPEC_KEYS.each do |key|
      unless existing_keys.include?(key)
        grade.spec_values.build(spec_key: key)
      end
    end
  end

  def grade_params
    params.require(:grade).permit(
      :name, :model_code, :is_base_grade,
      spec_values_attributes: [
        :id, :spec_key, :spec_value, :_destroy,
        spec_tags_attributes: [:id, :tag_type, :source_url, :_destroy],
        spec_comments_attributes: [:id, :content, :_destroy]
      ]
    )
  end
end
