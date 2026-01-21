class ArticleCar < ApplicationRecord
  belongs_to :article
  belongs_to :car

  validates :article_id, uniqueness: { scope: :car_id }
end
