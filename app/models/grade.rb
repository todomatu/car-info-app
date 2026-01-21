class Grade < ApplicationRecord
  belongs_to :car
  has_many :spec_values, dependent: :destroy

  validates :name, presence: true

  scope :base_grades, -> { where(is_base_grade: true) }
  scope :recent, -> { order(updated_at: :desc) }
end
