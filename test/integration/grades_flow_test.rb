require "test_helper"

class GradesFlowTest < ActionDispatch::IntegrationTest
  setup do
    @car = cars(:toyota_landcruiser)
    @grade = grades(:landcruiser_base)
  end

  # === 詳細表示テスト ===

  test "グレードの詳細ページにアクセスできる" do
    get car_grade_path(@car, @grade)
    assert_response :success
    assert_match @grade.name, response.body
  end

  test "グレード詳細ページでスペック値が表示される" do
    get car_grade_path(@car, @grade)
    assert_response :success
    # スペック値が表示されていることを確認
    assert_match "V6ツインターボ", response.body  # engine_type
  end

  test "グレード詳細ページでタグが表示される" do
    get car_grade_path(@car, @grade)
    assert_response :success
    # タグが存在することを確認（公式情報タグ）
    assert_match(/公式情報|official/i, response.body)
  end

  # === 新規作成テスト ===

  test "グレードの新規作成フォームにアクセスできる" do
    get new_car_grade_path(@car)
    assert_response :success
    assert_select "form"
  end

  test "有効なデータでグレードを作成できる" do
    assert_difference "Grade.count", 1 do
      post car_grades_path(@car), params: {
        grade: {
          name: "GR Sport",
          model_code: "VJA300W-GRSPT",
          is_base_grade: false
        }
      }
    end

    new_grade = Grade.find_by(name: "GR Sport")
    assert_not_nil new_grade
    assert_redirected_to car_grade_path(@car, new_grade)
  end

  test "無効なデータでグレードを作成するとエラーが表示される" do
    assert_no_difference "Grade.count" do
      post car_grades_path(@car), params: {
        grade: {
          name: "",  # 名前が空
          model_code: "TEST"
        }
      }
    end

    assert_response :unprocessable_content
  end

  # === 編集テスト ===

  test "グレードの編集フォームにアクセスできる" do
    get edit_car_grade_path(@car, @grade)
    assert_response :success
    assert_select "form"
  end

  test "有効なデータでグレードを更新できる" do
    patch car_grade_path(@car, @grade), params: {
      grade: {
        name: "GX Premium",
        model_code: "VJA300W-PREMIUM"
      }
    }

    assert_redirected_to car_grade_path(@car, @grade)
    @grade.reload
    assert_equal "GX Premium", @grade.name
  end

  # === 削除テスト ===

  test "グレードを削除できる" do
    grade_to_delete = grades(:landcruiser_top)

    assert_difference "Grade.count", -1 do
      delete car_grade_path(@car, grade_to_delete)
    end

    assert_redirected_to car_path(@car)
  end

  test "グレードを削除すると関連するスペック値も削除される" do
    spec_values_count = @grade.spec_values.count

    assert_difference "SpecValue.count", -spec_values_count do
      delete car_grade_path(@car, @grade)
    end
  end

  # === スペック値の作成テスト（グレード作成後に追加） ===

  test "グレード作成後にスペック値を追加できる" do
    # グレードを作成
    post car_grades_path(@car), params: {
      grade: {
        name: "VX",
        model_code: "VJA300W-VX"
      }
    }

    new_grade = Grade.find_by(name: "VX")
    assert_not_nil new_grade

    # スペック値を直接作成
    new_grade.spec_values.create!(spec_key: "fuel_type", spec_value: "軽油")
    assert_equal 1, new_grade.spec_values.count
    assert_equal "軽油", new_grade.spec_values.first.spec_value
  end

  # === ネストリソースのフロー全体テスト ===

  test "車からグレード作成までの一連のフローが動作する" do
    # 1. 車の詳細ページにアクセス
    get car_path(@car)
    assert_response :success

    # 2. グレード新規作成フォームにアクセス
    get new_car_grade_path(@car)
    assert_response :success

    # 3. グレードを作成
    post car_grades_path(@car), params: {
      grade: {
        name: "AX",
        model_code: "VJA300W-AX",
        is_base_grade: false
      }
    }

    new_grade = Grade.find_by(name: "AX")
    assert_not_nil new_grade

    # 4. スペック値を追加
    new_grade.spec_values.create!(spec_key: "engine_type", spec_value: "V6ディーゼルターボ")
    new_grade.spec_values.create!(spec_key: "displacement", spec_value: "3346cc")

    # 5. グレード詳細ページを確認
    get car_grade_path(@car, new_grade)
    assert_response :success
    assert_match "AX", response.body
    assert_match "V6ディーゼルターボ", response.body

    # 6. 車の詳細ページに戻って新しいグレードが表示されていることを確認
    get car_path(@car)
    assert_response :success
    assert_match "AX", response.body
  end
end
