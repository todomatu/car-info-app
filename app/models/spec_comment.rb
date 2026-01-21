class SpecComment < ApplicationRecord
  belongs_to :spec_value

  validates :content, presence: true
end
