require "test_helper"

class FullWorkflowTest < ActionDispatch::IntegrationTest
  # === 車 → グレード → スペック値 → タグ/コメント の完全フロー ===

  test "車からスペック値のタグ・コメントまでの完全なワークフロー" do
    # 1. 新しい車を作成
    post cars_path, params: {
      car: {
        name: "フェアレディZ",
        maker: "日産",
        year: 2023,
        body_type: "クーペ",
        rating: 5,
        quick_note: "伝統のスポーツカー"
      }
    }
    car = Car.find_by(name: "フェアレディZ")
    assert_not_nil car

    # 2. グレードを作成
    post car_grades_path(car), params: {
      grade: {
        name: "Version S",
        model_code: "RZ34",
        is_base_grade: true
      }
    }
    grade = car.grades.find_by(name: "Version S")
    assert_not_nil grade

    # 3. スペック値を追加
    grade.spec_values.create!(spec_key: "engine_type", spec_value: "V6ツインターボ")
    grade.spec_values.create!(spec_key: "horsepower", spec_value: "405ps")
    grade.spec_values.create!(spec_key: "displacement", spec_value: "2997cc")
    assert_equal 3, grade.spec_values.count

    # 4. スペック値にタグとコメントを追加
    spec_value = grade.spec_values.find_by(spec_key: "horsepower")
    spec_value.spec_tags.create!(tag_type: "official", source_url: "https://nissan.co.jp/z")
    spec_value.spec_comments.create!(content: "MT仕様のみ")

    # 5. グレード詳細ページで確認
    get car_grade_path(car, grade)
    assert_response :success
    assert_match "405ps", response.body
    assert_match(/公式情報|official/i, response.body)

    # 6. 関連記事を作成
    post articles_path, params: {
      article: {
        url: "https://example.com/z-review",
        title: "新型Zレビュー",
        comment: "待望の新型"
      },
      car_ids: [car.id]
    }

    # 7. 記事が車に紐付いていることを確認
    get articles_path(car_id: car.id)
    assert_response :success
    assert_match "新型Zレビュー", response.body

    # 8. 車の詳細ページでグレードが表示される
    get car_path(car)
    assert_response :success
    assert_match "Version S", response.body

    # クリーンアップ確認: 車を削除すると全て削除される
    grade_id = grade.id
    spec_value_ids = grade.spec_values.pluck(:id)
    article_car_count = car.article_cars.count

    delete car_path(car)

    assert_nil Car.find_by(name: "フェアレディZ")
    assert_nil Grade.find_by(id: grade_id)
    spec_value_ids.each { |id| assert_nil SpecValue.find_by(id: id) }
  end

  # === 複数グレードの比較ワークフロー ===

  test "同一車種の複数グレードを管理できる" do
    car = cars(:toyota_landcruiser)

    # 既存のグレード数を確認
    initial_grades_count = car.grades.count

    # 新しいグレードを追加
    post car_grades_path(car), params: {
      grade: {
        name: "GR Sport",
        model_code: "VJA300W-GRS",
        is_base_grade: false
      }
    }

    car.reload
    assert_equal initial_grades_count + 1, car.grades.count

    # スペック値を追加
    new_grade = car.grades.find_by(name: "GR Sport")
    new_grade.spec_values.create!(spec_key: "suspension_type", spec_value: "GR専用チューニング")

    # 車詳細ページで全グレードが表示される
    get car_path(car)
    assert_response :success
    assert_match "GX", response.body
    assert_match "ZX", response.body
    assert_match "GR Sport", response.body
  end

  # === スペック値の重複チェックワークフロー ===

  test "同一グレード内でスペックキーの重複は許可されない" do
    car = cars(:honda_civic)
    grade = grades(:civic_base)

    # 既存のengine_typeを持つスペック値がある
    existing_spec = grade.spec_values.find_by(spec_key: "engine_type")
    assert_not_nil existing_spec

    # 重複するスペックキーでの作成を試みる
    duplicate_spec = SpecValue.new(
      grade: grade,
      spec_key: "engine_type",
      spec_value: "別のエンジン"
    )
    assert_not duplicate_spec.valid?
  end

  # === 記事と複数車種の関連付けワークフロー ===

  test "1つの記事を複数の車に関連付けできる" do
    car1 = cars(:toyota_landcruiser)
    car2 = cars(:nissan_gt_r)

    post articles_path, params: {
      article: {
        url: "https://example.com/comparison",
        title: "SUVとスポーツカー比較"
      },
      car_ids: [car1.id, car2.id]
    }

    article = Article.find_by(title: "SUVとスポーツカー比較")
    assert_equal 2, article.cars.count

    # 両方の車のフィルターで表示される
    get articles_path(car_id: car1.id)
    assert_match "SUVとスポーツカー比較", response.body

    get articles_path(car_id: car2.id)
    assert_match "SUVとスポーツカー比較", response.body
  end

  # === データ整合性テスト ===

  test "グレード削除時にスペック値、タグ、コメントが連鎖削除される" do
    car = cars(:toyota_landcruiser)
    grade = grades(:landcruiser_base)

    spec_value_ids = grade.spec_values.pluck(:id)
    tag_ids = SpecTag.where(spec_value_id: spec_value_ids).pluck(:id)
    comment_ids = SpecComment.where(spec_value_id: spec_value_ids).pluck(:id)

    delete car_grade_path(car, grade)

    # 全て削除されている
    assert_nil Grade.find_by(id: grade.id)
    spec_value_ids.each { |id| assert_nil SpecValue.find_by(id: id) }
    tag_ids.each { |id| assert_nil SpecTag.find_by(id: id) }
    comment_ids.each { |id| assert_nil SpecComment.find_by(id: id) }
  end

  # === ページ遷移フローテスト ===

  test "典型的なユーザー操作フローが正常に動作する" do
    # 1. トップページ（車一覧）にアクセス
    get root_path
    assert_response :success

    # 2. 車の詳細を見る
    car = cars(:toyota_landcruiser)
    get car_path(car)
    assert_response :success

    # 3. グレードの詳細を見る
    grade = grades(:landcruiser_base)
    get car_grade_path(car, grade)
    assert_response :success

    # 4. 記事一覧を見る
    get articles_path
    assert_response :success

    # 5. 特定の車の記事だけを見る
    get articles_path(car_id: car.id)
    assert_response :success

    # 6. 新しい車を追加
    get new_car_path
    assert_response :success

    # 7. 車の編集
    get edit_car_path(car)
    assert_response :success

    # 8. グレードの追加
    get new_car_grade_path(car)
    assert_response :success
  end
end
