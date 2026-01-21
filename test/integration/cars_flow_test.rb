require "test_helper"

class CarsFlowTest < ActionDispatch::IntegrationTest
  # === 一覧表示テスト ===

  test "ルートページで車一覧が表示される" do
    get root_path
    assert_response :success
    assert_select "h1", /マイコレクション|車/
  end

  test "車一覧ページにアクセスできる" do
    get cars_path
    assert_response :success
  end

  test "車一覧にフィクスチャの車が表示される" do
    get cars_path
    assert_response :success
    assert_match "ランドクルーザー", response.body
  end

  # === 詳細表示テスト ===

  test "車の詳細ページにアクセスできる" do
    car = cars(:toyota_landcruiser)
    get car_path(car)
    assert_response :success
    assert_match car.name, response.body
    assert_match car.maker, response.body
  end

  test "車の詳細ページでグレード一覧が表示される" do
    car = cars(:toyota_landcruiser)
    get car_path(car)
    assert_response :success
    assert_match "GX", response.body  # landcruiser_base grade
  end

  # === 新規作成テスト ===

  test "車の新規作成フォームにアクセスできる" do
    get new_car_path
    assert_response :success
    assert_select "form"
  end

  test "有効なデータで車を作成できる" do
    assert_difference "Car.count", 1 do
      post cars_path, params: {
        car: {
          name: "アクア",
          maker: "トヨタ",
          year: 2023,
          body_type: "ハッチバック",
          rating: 4,
          quick_note: "燃費が良い"
        }
      }
    end

    assert_redirected_to car_path(Car.last)
    follow_redirect!
    assert_match "アクア", response.body
  end

  test "無効なデータで車を作成するとエラーが表示される" do
    assert_no_difference "Car.count" do
      post cars_path, params: {
        car: {
          name: "",  # 名前が空
          maker: "トヨタ"
        }
      }
    end

    assert_response :unprocessable_content
  end

  # === 編集テスト ===

  test "車の編集フォームにアクセスできる" do
    car = cars(:honda_civic)
    get edit_car_path(car)
    assert_response :success
    assert_select "form"
    assert_select "input[value=?]", car.name
  end

  test "有効なデータで車を更新できる" do
    car = cars(:honda_civic)
    patch car_path(car), params: {
      car: {
        name: "シビック タイプR",
        rating: 5
      }
    }

    assert_redirected_to car_path(car)
    follow_redirect!
    assert_match "シビック タイプR", response.body

    car.reload
    assert_equal "シビック タイプR", car.name
    assert_equal 5, car.rating
  end

  test "無効なデータで車を更新するとエラーが表示される" do
    car = cars(:honda_civic)
    patch car_path(car), params: {
      car: {
        name: "",  # 名前が空
        rating: 10  # 範囲外
      }
    }

    assert_response :unprocessable_content
  end

  # === 削除テスト ===

  test "車を削除できる" do
    car = cars(:car_without_rating)

    assert_difference "Car.count", -1 do
      delete car_path(car)
    end

    assert_redirected_to cars_path
  end

  test "車を削除すると関連するグレードも削除される" do
    car = cars(:toyota_landcruiser)
    grades_count = car.grades.count

    assert_difference "Grade.count", -grades_count do
      delete car_path(car)
    end
  end

  # === ページネーションテスト ===

  test "ページネーションが機能する" do
    # 複数ページ分の車を作成
    12.times do |i|
      Car.create!(name: "テスト車#{i}", maker: "テストメーカー")
    end

    get cars_path
    assert_response :success

    # ページネーションリンクが存在することを確認
    get cars_path(page: 2)
    assert_response :success
  end

  # === フロー全体のテスト ===

  test "車の作成から削除までの一連のフローが動作する" do
    # 1. 一覧ページにアクセス
    get cars_path
    assert_response :success

    # 2. 新規作成フォームにアクセス
    get new_car_path
    assert_response :success

    # 3. 車を作成
    post cars_path, params: {
      car: {
        name: "スープラ",
        maker: "トヨタ",
        year: 2023,
        body_type: "クーペ",
        rating: 5
      }
    }
    car = Car.find_by(name: "スープラ")
    assert_not_nil car
    assert_redirected_to car_path(car)

    # 4. 詳細ページを確認
    get car_path(car)
    assert_response :success
    assert_match "スープラ", response.body

    # 5. 編集フォームにアクセス
    get edit_car_path(car)
    assert_response :success

    # 6. 更新
    patch car_path(car), params: {
      car: { quick_note: "復活のスープラ" }
    }
    assert_redirected_to car_path(car)

    # 7. 削除
    delete car_path(car)
    assert_redirected_to cars_path
    assert_nil Car.find_by(name: "スープラ")
  end
end
