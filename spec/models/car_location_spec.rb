# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CarLocation, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:car) }
    it { is_expected.to belong_to(:location) }
  end
end
