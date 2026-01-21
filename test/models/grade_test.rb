require "test_helper"

class GradeTest < ActiveSupport::TestCase
  # === バリデーションテスト ===

  test "有効なグレードを作成できる" do
    car = cars(:honda_civic)
    grade = Grade.new(
      car: car,
      name: "EX",
      model_code: "FL1-200",
      is_base_grade: false
    )
    assert grade.valid?
  end

  test "名前がない場合は無効" do
    car = cars(:honda_civic)
    grade = Grade.new(car: car, name: nil)
    assert_not grade.valid?
    assert grade.errors[:name].any?
  end

  test "carがない場合は無効" do
    grade = Grade.new(name: "テストグレード")
    assert_not grade.valid?
    assert grade.errors[:car].any?
  end

  test "model_codeはオプション" do
    car = cars(:honda_civic)
    grade = Grade.new(car: car, name: "グレード名")
    assert grade.valid?
  end

  test "is_base_gradeはオプション" do
    car = cars(:honda_civic)
    grade = Grade.new(car: car, name: "グレード名")
    assert grade.valid?
  end

  # === 関連テスト ===

  test "グレードは車に属する" do
    grade = grades(:landcruiser_base)
    assert_equal "ランドクルーザー", grade.car.name
  end

  test "グレードは複数のspec_valuesを持てる" do
    grade = grades(:landcruiser_base)
    assert grade.spec_values.count >= 2
  end

  test "グレードを削除するとspec_valuesも削除される" do
    grade = grades(:landcruiser_base)
    spec_values_count = grade.spec_values.count

    assert_difference "SpecValue.count", -spec_values_count do
      grade.destroy
    end
  end

  # === スコープテスト ===

  test "base_gradesスコープは基本グレードのみ返す" do
    base_grades = Grade.base_grades
    assert base_grades.all?(&:is_base_grade)
  end

  test "recentスコープはupdated_atの降順で返す" do
    grades = Grade.recent
    if grades.count >= 2
      assert grades.first.updated_at >= grades.last.updated_at
    end
  end

  # === カスケード削除テスト ===

  test "車を削除するとグレードも削除される" do
    car = cars(:toyota_landcruiser)
    grade_ids = car.grades.pluck(:id)

    car.destroy

    grade_ids.each do |id|
      assert_nil Grade.find_by(id: id)
    end
  end
end
