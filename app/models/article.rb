class Article < ApplicationRecord
  belongs_to :location, optional: true
  has_many :article_cars, dependent: :destroy
  has_many :cars, through: :article_cars

  validates :url, presence: true
  validates :url, format: { with: URI::DEFAULT_PARSER.make_regexp, message: "は有効なURLを入力してください" }

  scope :recent, -> { order(created_at: :desc) }
  scope :for_car, ->(car_id) { joins(:article_cars).where(article_cars: { car_id: car_id }) }
  scope :for_location, ->(location_id) { where(location_id: location_id) }
end
