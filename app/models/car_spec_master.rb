class CarSpecMaster < ApplicationRecord
  # バリデーション
  validates :name, presence: true
  validates :maker, presence: true
  validates :model_year_start, presence: true

  # 現行モデル判定
  scope :current_models, -> { where(model_year_end: nil) }

  # 生産終了モデル
  scope :discontinued, -> { where.not(model_year_end: nil) }

  # 旧車（10年以上前）
  scope :classic, -> {
    threshold = Time.current.year - 10
    where("model_year_start < ?", threshold)
  }

  # 名前検索
  scope :search_by_name, ->(query) {
    where("name LIKE ? OR maker LIKE ?", "%#{query}%", "%#{query}%")
  }

  # 最新順
  scope :newest_first, -> { order(model_year_start: :desc) }

  # 古い順
  scope :oldest_first, -> { order(model_year_start: :asc) }

  def current_model?
    model_year_end.nil?
  end

  def display_years
    if model_year_end
      "#{model_year_start}-#{model_year_end}"
    else
      "#{model_year_start}-現行"
    end
  end
end
