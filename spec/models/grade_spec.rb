# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Grade, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:car) }
    it { is_expected.to have_many(:spec_values).dependent(:destroy) }
  end

  describe 'validations' do
    describe 'name' do
      context 'when is_base_grade is true' do
        it 'is valid without name' do
          car = create(:car)
          car.grades.destroy_all
          grade = build(:grade, :base_grade, car: car, name: nil)
          expect(grade).to be_valid
        end

        it 'is valid with name' do
          car = create(:car)
          car.grades.destroy_all
          grade = build(:grade, :base_grade, car: car, name: 'Base')
          expect(grade).to be_valid
        end
      end

      context 'when is_base_grade is false' do
        it 'is invalid without name' do
          car = create(:car)
          grade = build(:grade, car: car, name: nil, is_base_grade: false)
          expect(grade).not_to be_valid
          expect(grade.errors[:name]).to be_present
        end

        it 'is valid with name' do
          car = create(:car)
          grade = build(:grade, car: car, name: 'Sport', is_base_grade: false)
          expect(grade).to be_valid
        end
      end
    end

    describe 'is_base_grade uniqueness' do
      it 'allows only one base grade per car' do
        car = create(:car)
        expect(car.grades.where(is_base_grade: true).count).to eq(1)

        duplicate = build(:grade, :base_grade, car: car)
        expect(duplicate).not_to be_valid
      end

      it 'allows base grades for different cars' do
        car1 = create(:car)
        car2 = create(:car)

        expect(car1.grades.where(is_base_grade: true).count).to eq(1)
        expect(car2.grades.where(is_base_grade: true).count).to eq(1)
      end
    end
  end

  describe 'scopes' do
    describe '.base_grades' do
      it 'returns only base grades' do
        car = create(:car)
        additional_grade = create(:grade, car: car, name: 'Sport')

        expect(Grade.base_grades).to include(car.default_grade)
        expect(Grade.base_grades).not_to include(additional_grade)
      end
    end

    describe '.recent' do
      it 'returns grades ordered by updated_at desc' do
        car = create(:car)
        # デフォルトグレードを除外した追加グレードでテスト
        old_grade = create(:grade, car: car, name: 'Old')
        old_grade.update_column(:updated_at, 1.day.ago)
        new_grade = create(:grade, car: car, name: 'New')
        new_grade.update_column(:updated_at, 1.hour.ago)

        # 追加したグレードのみでテスト
        additional_grades = car.grades.where(is_base_grade: false).recent
        expect(additional_grades.first).to eq(new_grade)
        expect(additional_grades.last).to eq(old_grade)
      end
    end
  end

  describe 'instance methods' do
    describe '#display_name' do
      it 'returns "基本グレード" for base grade without name' do
        car = create(:car)
        grade = car.default_grade
        grade.update_column(:name, nil)

        expect(grade.display_name).to eq('基本グレード')
      end

      it 'returns the name for base grade with name' do
        car = create(:car)
        grade = car.default_grade
        grade.update(name: 'Standard')

        expect(grade.display_name).to eq('Standard')
      end

      it 'returns the name for non-base grade' do
        car = create(:car)
        grade = create(:grade, car: car, name: 'Sport')

        expect(grade.display_name).to eq('Sport')
      end

      it 'returns "グレード" for non-base grade without name' do
        car = create(:car)
        grade = build(:grade, car: car, is_base_grade: false)
        grade.save(validate: false)
        grade.update_column(:name, nil)

        expect(grade.display_name).to eq('グレード')
      end
    end
  end
end
