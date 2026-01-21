class SpecValue < ApplicationRecord
  belongs_to :grade

  # スペック項目の定義
  SPEC_KEYS = %w[
    frame_type engine_type suspension_type drive_system has_diff_lock
    displacement horsepower fuel_type fuel_efficiency torque_specs
    length_mm width_mm height_mm wheelbase_mm ground_clearance_mm
    brake_type tire_size safety_features
  ].freeze

  validates :spec_key, presence: true, inclusion: { in: SPEC_KEYS }
  validates :grade_id, uniqueness: { scope: :spec_key }
end
