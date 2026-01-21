require "test_helper"

class CarTest < ActiveSupport::TestCase
  # === バリデーションテスト ===

  test "有効な車を作成できる" do
    car = Car.new(
      name: "プリウス",
      maker: "トヨタ",
      year: 2023,
      body_type: "ハッチバック",
      rating: 4
    )
    assert car.valid?
  end

  test "名前がない場合は無効" do
    car = Car.new(maker: "トヨタ")
    assert_not car.valid?
    assert car.errors[:name].any?
  end

  test "ratingが1未満の場合は無効" do
    car = Car.new(name: "テスト", rating: 0)
    assert_not car.valid?
    assert car.errors[:rating].any?
  end

  test "ratingが5より大きい場合は無効" do
    car = Car.new(name: "テスト", rating: 6)
    assert_not car.valid?
    assert car.errors[:rating].any?
  end

  test "ratingが1から5の範囲なら有効" do
    (1..5).each do |rating|
      car = Car.new(name: "テスト", rating: rating)
      assert car.valid?, "rating #{rating} should be valid"
    end
  end

  test "ratingがnilでも有効" do
    car = Car.new(name: "テスト", rating: nil)
    assert car.valid?
  end

  test "yearが1900以下の場合は無効" do
    car = Car.new(name: "テスト", year: 1900)
    assert_not car.valid?
    assert car.errors[:year].any?
  end

  test "yearが2030より大きい場合は無効" do
    car = Car.new(name: "テスト", year: 2031)
    assert_not car.valid?
    assert car.errors[:year].any?
  end

  test "yearが有効な範囲なら有効" do
    car = Car.new(name: "テスト", year: 2020)
    assert car.valid?
  end

  test "yearがnilでも有効" do
    car = Car.new(name: "テスト", year: nil)
    assert car.valid?
  end

  # === 関連テスト ===

  test "車は複数のグレードを持てる" do
    car = cars(:toyota_landcruiser)
    assert_equal 2, car.grades.count
  end

  test "車を削除するとグレードも削除される" do
    car = cars(:toyota_landcruiser)
    grades_count = car.grades.count

    assert_difference "Grade.count", -grades_count do
      car.destroy
    end
  end

  test "車は複数の記事を持てる" do
    car = cars(:toyota_landcruiser)
    assert car.articles.any?
  end

  test "車を通してspec_valuesにアクセスできる" do
    car = cars(:toyota_landcruiser)
    assert car.spec_values.any?
  end

  # === 定数テスト ===

  test "BODY_TYPESが定義されている" do
    assert Car::BODY_TYPES.include?("セダン")
    assert Car::BODY_TYPES.include?("SUV")
    assert Car::BODY_TYPES.frozen?
  end

  test "DRIVE_SYSTEMSが定義されている" do
    assert Car::DRIVE_SYSTEMS.include?("FF")
    assert Car::DRIVE_SYSTEMS.include?("4WD")
    assert Car::DRIVE_SYSTEMS.frozen?
  end

  test "FUEL_TYPESが定義されている" do
    assert Car::FUEL_TYPES.include?("ガソリン")
    assert Car::FUEL_TYPES.include?("EV")
    assert Car::FUEL_TYPES.frozen?
  end

  test "SAFETY_FEATURESが定義されている" do
    assert Car::SAFETY_FEATURES.include?("ABS")
    assert Car::SAFETY_FEATURES.include?("エアバッグ")
    assert Car::SAFETY_FEATURES.frozen?
  end

  # === スコープテスト ===

  test "recentスコープはupdated_atの降順で返す" do
    cars = Car.recent
    assert cars.first.updated_at >= cars.last.updated_at
  end

  test "by_makerスコープはメーカーでフィルタリングする" do
    toyota_cars = Car.by_maker("トヨタ")
    assert toyota_cars.all? { |car| car.maker == "トヨタ" }
  end

  # === nested_attributesテスト ===

  test "accepts_nested_attributes_for gradesが機能する" do
    car = Car.new(
      name: "新車",
      grades_attributes: [
        { name: "ベースグレード", is_base_grade: true }
      ]
    )
    assert car.save
    assert_equal 1, car.grades.count
  end
end
