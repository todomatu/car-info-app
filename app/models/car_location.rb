class CarLocation < ApplicationRecord
  belongs_to :car
  belongs_to :location

  validates :car_id, presence: true
  validates :location_id, presence: true
  validates :car_id, uniqueness: { scope: :location_id }

  scope :recent, -> { order(visited_date: :desc) }
end
