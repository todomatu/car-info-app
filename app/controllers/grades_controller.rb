class GradesController < ApplicationController
  before_action :set_car, only: %i[new create show edit update destroy]
  before_action :set_grade, only: %i[show edit update destroy]

  # GET /cars/1/grades/new
  def new
    @grade = @car.grades.build
  end

  # GET /cars/1/grades/1
  def show
  end

  # GET /cars/1/grades/1/edit
  def edit
  end

  # POST /cars/1/grades
  def create
    @grade = @car.grades.build(grade_params)

    if @grade.save
      redirect_to car_grade_path(@car, @grade), notice: t('grades.messages.created')
    else
      render :new, status: :unprocessable_content
    end
  end

  # PATCH/PUT /cars/1/grades/1
  def update
    if @grade.update(grade_params)
      redirect_to car_grade_path(@car, @grade), notice: t('grades.messages.updated'), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /cars/1/grades/1
  def destroy
    @grade.destroy!
    redirect_to car_path(@car), notice: t('grades.messages.deleted'), status: :see_other
  end

  private

  def set_car
    @car = Car.find(params.expect(:car_id))
  end

  def set_grade
    @grade = @car.grades.find(params.expect(:id))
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
