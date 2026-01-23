class Car < ApplicationRecord
  has_many :grades, dependent: :destroy
  has_many :spec_values, through: :grades
  has_many :article_cars, dependent: :destroy
  has_many :articles, through: :article_cars
  has_many :car_locations, dependent: :destroy
  has_many :locations, through: :car_locations
  has_many_attached :images

  validates :name, presence: true
  validates :rating, numericality: { in: 1..5, allow_nil: true }
  validates :year, numericality: { greater_than: 1900, less_than_or_equal_to: 2030, allow_nil: true }

  accepts_nested_attributes_for :grades, allow_destroy: true, reject_if: :all_blank

  after_create :create_default_grade

  BODY_TYPES = %w[セダン SUV ハッチバック ワゴン クーペ ミニバン 軽自動車 オープン その他].freeze
  DRIVE_SYSTEMS = %w[FF FR MR RR 4WD AWD その他].freeze
  FUEL_TYPES = %w[ガソリン 軽油 ハイブリッド PHEV EV その他].freeze

  SAFETY_FEATURES = [
    'ABS',
    '横滑り防止装置(ESP)',
    'エアバッグ',
    '自動ブレーキ',
    '車線逸脱警報',
    'バックカメラ',
    'クルーズコントロール',
    'デフロック'
  ].freeze

  scope :recent, -> { order(updated_at: :desc) }
  scope :by_maker, ->(maker) { where(maker: maker) }

  # デフォルトグレードを取得
  def default_grade
    grades.find_by(is_base_grade: true)
  end

  # デフォルトグレードが存在するか確認
  def has_default_grade?
    grades.exists?(is_base_grade: true)
  end

  # デフォルトグレードを確保（存在しなければ作成）
  def ensure_default_grade
    default_grade || grades.create!(is_base_grade: true)
  end

  private

  def create_default_grade
    grades.create!(is_base_grade: true) unless has_default_grade?
  end
end
