class Location < ApplicationRecord
  has_many :car_locations, dependent: :destroy
  has_many :cars, through: :car_locations

  LOCATION_TYPES = %w[dealership showroom track test_facility garage service_center parking_area other].freeze

  validates :name, presence: true
  validates :latitude, presence: true, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }
  validates :location_type, presence: true, inclusion: { in: LOCATION_TYPES }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_type, ->(type) { where(location_type: type) }
end
