require "test_helper"

class SpecValueTest < ActiveSupport::TestCase
  # === バリデーションテスト ===

  test "有効なスペック値を作成できる" do
    grade = grades(:civic_base)
    spec_value = SpecValue.new(
      grade: grade,
      spec_key: "fuel_type",
      spec_value: "ガソリン"
    )
    assert spec_value.valid?
  end

  test "spec_keyがない場合は無効" do
    grade = grades(:civic_base)
    spec_value = SpecValue.new(grade: grade, spec_key: nil)
    assert_not spec_value.valid?
    assert spec_value.errors[:spec_key].any?
  end

  test "spec_keyがSPEC_KEYSに含まれない場合は無効" do
    grade = grades(:civic_base)
    spec_value = SpecValue.new(grade: grade, spec_key: "invalid_key")
    assert_not spec_value.valid?
    assert spec_value.errors[:spec_key].any?
  end

  test "有効なspec_keyなら有効" do
    grade = grades(:civic_base)
    SpecValue::SPEC_KEYS.each do |key|
      # 既存のキーと重複しない場合のみテスト
      next if grade.spec_values.exists?(spec_key: key)

      spec_value = SpecValue.new(grade: grade, spec_key: key, spec_value: "test")
      assert spec_value.valid?, "spec_key '#{key}' should be valid"
    end
  end

  test "同じグレードに同じspec_keyは重複不可" do
    grade = grades(:landcruiser_base)
    existing = spec_values(:landcruiser_engine)

    duplicate = SpecValue.new(
      grade: grade,
      spec_key: existing.spec_key,
      spec_value: "別の値"
    )
    assert_not duplicate.valid?
    assert duplicate.errors[:grade_id].any?
  end

  test "異なるグレードなら同じspec_keyが使える" do
    grade1 = grades(:landcruiser_base)
    grade2 = grades(:civic_base)

    spec1 = SpecValue.new(grade: grade1, spec_key: "fuel_efficiency", spec_value: "10km/L")
    spec2 = SpecValue.new(grade: grade2, spec_key: "fuel_efficiency", spec_value: "15km/L")

    # grade1にfuel_efficiencyがなければ有効
    unless grade1.spec_values.exists?(spec_key: "fuel_efficiency")
      assert spec1.valid?
    end

    # grade2にfuel_efficiencyがなければ有効
    unless grade2.spec_values.exists?(spec_key: "fuel_efficiency")
      assert spec2.valid?
    end
  end

  # === 関連テスト ===

  test "スペック値はグレードに属する" do
    spec_value = spec_values(:landcruiser_engine)
    assert_equal "GX", spec_value.grade.name
  end

  test "スペック値は複数のタグを持てる" do
    spec_value = spec_values(:landcruiser_engine)
    assert spec_value.spec_tags.any?
  end

  test "スペック値は複数のコメントを持てる" do
    spec_value = spec_values(:landcruiser_engine)
    assert spec_value.spec_comments.any?
  end

  test "スペック値を削除するとタグも削除される" do
    spec_value = spec_values(:landcruiser_engine)
    tags_count = spec_value.spec_tags.count

    assert_difference "SpecTag.count", -tags_count do
      spec_value.destroy
    end
  end

  test "スペック値を削除するとコメントも削除される" do
    spec_value = spec_values(:landcruiser_engine)
    comments_count = spec_value.spec_comments.count

    assert_difference "SpecComment.count", -comments_count do
      spec_value.destroy
    end
  end

  # === 定数テスト ===

  test "SPEC_KEYSが定義されている" do
    assert SpecValue::SPEC_KEYS.include?("engine_type")
    assert SpecValue::SPEC_KEYS.include?("displacement")
    assert SpecValue::SPEC_KEYS.include?("horsepower")
    assert SpecValue::SPEC_KEYS.frozen?
  end

  test "SPEC_KEYSに全ての期待されるキーが含まれる" do
    expected_keys = %w[
      frame_type engine_type suspension_type drive_system has_diff_lock
      displacement horsepower fuel_type fuel_efficiency torque_specs
      length_mm width_mm height_mm wheelbase_mm ground_clearance_mm
      brake_type tire_size safety_features
    ]

    expected_keys.each do |key|
      assert_includes SpecValue::SPEC_KEYS, key, "SPEC_KEYS should include '#{key}'"
    end
  end

  # === メソッドテスト ===

  test "has_comments?はコメントがある場合trueを返す" do
    spec_value = spec_values(:landcruiser_engine)
    assert spec_value.has_comments?
  end

  test "has_comments?はコメントがない場合falseを返す" do
    grade = grades(:landcruiser_top)
    spec_value = SpecValue.create!(
      grade: grade,
      spec_key: "brake_type",
      spec_value: "ディスク"
    )
    assert_not spec_value.has_comments?
  end

  test "has_tags?はタグがある場合trueを返す" do
    spec_value = spec_values(:landcruiser_engine)
    assert spec_value.has_tags?
  end

  test "has_tags?はタグがない場合falseを返す" do
    grade = grades(:landcruiser_top)
    spec_value = SpecValue.create!(
      grade: grade,
      spec_key: "tire_size",
      spec_value: "265/55R20"
    )
    assert_not spec_value.has_tags?
  end

  # === nested_attributesテスト ===

  test "accepts_nested_attributes_for spec_tagsが機能する" do
    grade = grades(:landcruiser_top)
    spec_value = SpecValue.new(
      grade: grade,
      spec_key: "frame_type",
      spec_value: "ラダーフレーム",
      spec_tags_attributes: [
        { tag_type: "official" }
      ]
    )
    assert spec_value.save
    assert_equal 1, spec_value.spec_tags.count
  end

  test "accepts_nested_attributes_for spec_commentsが機能する" do
    grade = grades(:landcruiser_top)
    spec_value = SpecValue.new(
      grade: grade,
      spec_key: "suspension_type",
      spec_value: "独立懸架",
      spec_comments_attributes: [
        { content: "前後独立懸架を採用" }
      ]
    )
    assert spec_value.save
    assert_equal 1, spec_value.spec_comments.count
  end
end
