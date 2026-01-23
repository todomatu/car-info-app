class ArticlesController < ApplicationController
  def index
    @articles = Article.includes(:cars, :location).recent.page(params[:page]).per(10)
    @new_article = Article.new
    @cars = Car.select(:id, :name, :maker).order(:name)
    @locations = Location.select(:id, :name).order(:name)

    # 車でフィルタリング（オプション）
    if params[:car_id].present?
      @articles = @articles.for_car(params[:car_id])
      @selected_car = Car.find(params[:car_id])
    end

    # ロケーションでフィルタリング（オプション）
    if params[:location_id].present?
      @articles = @articles.for_location(params[:location_id])
      @selected_location = Location.find(params[:location_id])
    end
  end

  def create
    @article = Article.new(article_params)
    if @article.save
      # 車との紐付け
      if params[:car_ids].present?
        params[:car_ids].each do |car_id|
          next if car_id.blank?
          @article.article_cars.create(car_id: car_id)
        end
      end

      # ロケーション詳細ページからの場合はそこに戻る
      if @article.location_id.present?
        redirect_to location_path(@article.location_id), notice: t('articles.messages.created')
      else
        redirect_to articles_path, notice: t('articles.messages.created')
      end
    else
      @articles = Article.includes(:cars, :location).recent.page(params[:page]).per(10)
      @new_article = @article
      @cars = Car.select(:id, :name, :maker).order(:name)
      @locations = Location.select(:id, :name).order(:name)
      render :index
    end
  end

  def destroy
    @article = Article.find(params[:id])
    location_id = @article.location_id
    @article.destroy

    # ロケーションに紐付いていた場合はロケーション詳細に戻る
    if location_id.present? && params[:return_to] == 'location'
      redirect_to location_path(location_id), notice: t('articles.messages.deleted'), status: :see_other
    else
      redirect_to articles_path, notice: t('articles.messages.deleted'), status: :see_other
    end
  end

  private

  def article_params
    params.require(:article).permit(:url, :title, :comment, :location_id)
  end
end
