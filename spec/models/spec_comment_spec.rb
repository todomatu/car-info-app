# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SpecComment, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:spec_value) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:content) }

    it 'is invalid without content' do
      car = create(:car)
      grade = car.default_grade
      spec_value = create(:spec_value, grade: grade, spec_key: 'engine_type')
      spec_comment = build(:spec_comment, spec_value: spec_value, content: nil)

      expect(spec_comment).not_to be_valid
    end

    it 'is valid with content' do
      car = create(:car)
      grade = car.default_grade
      spec_value = create(:spec_value, grade: grade, spec_key: 'engine_type')
      spec_comment = build(:spec_comment, spec_value: spec_value, content: 'Test comment')

      expect(spec_comment).to be_valid
    end
  end
end
