class SpecValue < ApplicationRecord
  belongs_to :grade
  has_many :spec_tags, dependent: :destroy
  has_many :spec_comments, dependent: :destroy

  accepts_nested_attributes_for :spec_tags, allow_destroy: true,
    reject_if: ->(attrs) { attrs['tag_type'].blank? }
  accepts_nested_attributes_for :spec_comments, allow_destroy: true,
    reject_if: ->(attrs) { attrs['content'].blank? }

  # スペック項目の定義
  SPEC_KEYS = %w[
    frame_type engine_type suspension_type drive_system has_diff_lock
    displacement horsepower fuel_type fuel_efficiency torque_specs
    length_mm width_mm height_mm wheelbase_mm ground_clearance_mm
    brake_type tire_size safety_features
    transmission_type generation
  ].freeze

  validates :spec_key, presence: true, inclusion: { in: SPEC_KEYS }
  validates :grade_id, uniqueness: { scope: :spec_key }

  def has_comments?
    spec_comments.any?
  end

  def has_tags?
    spec_tags.any?
  end
end
