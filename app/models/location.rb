class Location < ApplicationRecord
  has_many :car_locations, dependent: :destroy
  has_many :cars, through: :car_locations
  has_many :articles, dependent: :nullify

  validates :name, presence: true
  validates :latitude, presence: true, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }

  scope :recent, -> { order(created_at: :desc) }
end
