class ArticlesController < ApplicationController
  def index
    @articles = Article.includes(:cars).recent.page(params[:page]).per(10)
    @new_article = Article.new
    @cars = Car.select(:id, :name, :maker).order(:name)

    # 車でフィルタリング（オプション）
    if params[:car_id].present?
      @articles = @articles.for_car(params[:car_id])
      @selected_car = Car.find(params[:car_id])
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
      redirect_to articles_path, notice: t('articles.messages.created')
    else
      @articles = Article.includes(:cars).recent.page(params[:page]).per(10)
      @new_article = @article  # バリデーション失敗時にフォームで再表示するため
      @cars = Car.select(:id, :name, :maker).order(:name)
      render :index
    end
  end

  def destroy
    @article = Article.find(params[:id])
    @article.destroy
    redirect_to articles_path, notice: t('articles.messages.deleted'), status: :see_other
  end

  private

  def article_params
    params.require(:article).permit(:url, :title, :comment)
  end
end
