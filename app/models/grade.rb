class Grade < ApplicationRecord
  belongs_to :car
  has_many :spec_values, dependent: :destroy

  accepts_nested_attributes_for :spec_values, allow_destroy: true, reject_if: :all_blank

  # デフォルトグレードは名前不要、追加グレードは名前必須
  validates :name, presence: true, unless: :is_base_grade?
  # 車ごとに基本グレードは1つだけ
  validates :is_base_grade, uniqueness: { scope: :car_id }, if: :is_base_grade?

  scope :base_grades, -> { where(is_base_grade: true) }
  scope :recent, -> { order(updated_at: :desc) }

  # 表示用の名前（デフォルトグレードは「基本グレード」と表示）
  def display_name
    if is_base_grade? && name.blank?
      "基本グレード"
    else
      name.presence || "グレード"
    end
  end
end
