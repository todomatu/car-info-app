require "test_helper"

class ArticlesFlowTest < ActionDispatch::IntegrationTest
  setup do
    @car = cars(:toyota_landcruiser)
  end

  # === 一覧表示テスト ===

  test "記事一覧ページにアクセスできる" do
    get articles_path
    assert_response :success
  end

  test "記事一覧にフィクスチャの記事が表示される" do
    get articles_path
    assert_response :success
    assert_match "ランドクルーザー試乗レビュー", response.body
  end

  test "記事一覧に新規作成フォームが表示される" do
    get articles_path
    assert_response :success
    assert_select "form"
    assert_select "input[name='article[url]']"
  end

  # === フィルタリングテスト ===

  test "車でフィルタリングできる" do
    get articles_path(car_id: @car.id)
    assert_response :success
    # ランドクルーザーに関連する記事のみ表示される
    assert_match "ランドクルーザー試乗レビュー", response.body
  end

  test "関連のない車でフィルタリングすると記事が表示されない" do
    car_without_articles = cars(:honda_civic)
    get articles_path(car_id: car_without_articles.id)
    assert_response :success
    # シビックには記事が紐付いていない
    assert_no_match "ランドクルーザー試乗レビュー", response.body
  end

  # === 記事作成テスト ===

  test "有効なデータで記事を作成できる" do
    assert_difference "Article.count", 1 do
      post articles_path, params: {
        article: {
          url: "https://example.com/new-article",
          title: "新しい記事",
          comment: "これは新しい記事です"
        }
      }
    end

    assert_redirected_to articles_path
    follow_redirect!
    assert_match "新しい記事", response.body
  end

  test "車と紐付けて記事を作成できる" do
    assert_difference ["Article.count", "ArticleCar.count"], 1 do
      post articles_path, params: {
        article: {
          url: "https://example.com/car-article",
          title: "車関連記事",
          comment: "特定の車に関する記事"
        },
        car_ids: [@car.id]
      }
    end

    new_article = Article.find_by(title: "車関連記事")
    assert_not_nil new_article
    assert_includes new_article.cars, @car
  end

  test "複数の車と紐付けて記事を作成できる" do
    car2 = cars(:honda_civic)

    assert_difference "Article.count", 1 do
      assert_difference "ArticleCar.count", 2 do
        post articles_path, params: {
          article: {
            url: "https://example.com/multi-car-article",
            title: "複数車種比較記事"
          },
          car_ids: [@car.id, car2.id]
        }
      end
    end

    new_article = Article.find_by(title: "複数車種比較記事")
    assert_equal 2, new_article.cars.count
  end

  test "無効なデータで記事を作成するとレコードが作成されない" do
    assert_no_difference "Article.count" do
      post articles_path, params: {
        article: {
          url: "",  # URLが空
          title: "タイトルだけ"
        }
      }
    end
    # バリデーションエラー時の挙動を確認（再レンダリングまたはリダイレクト）
  end

  test "無効なURL形式で記事を作成するとレコードが作成されない" do
    assert_no_difference "Article.count" do
      post articles_path, params: {
        article: {
          url: "not-a-valid-url",
          title: "無効なURL"
        }
      }
    end
  end

  # === 記事削除テスト ===

  test "記事を削除できる" do
    article = articles(:ev_trend)

    assert_difference "Article.count", -1 do
      delete article_path(article)
    end

    assert_redirected_to articles_path
  end

  test "記事を削除しても紐付いた車は削除されない" do
    article = articles(:landcruiser_review)
    car_id = article.cars.first.id

    delete article_path(article)

    assert Car.exists?(car_id)
  end

  test "記事を削除すると紐付けも削除される" do
    article = articles(:landcruiser_review)
    article_car_count = article.article_cars.count

    assert_difference "ArticleCar.count", -article_car_count do
      delete article_path(article)
    end
  end

  # === フロー全体のテスト ===

  test "記事の作成から削除までの一連のフローが動作する" do
    # 1. 記事一覧ページにアクセス
    get articles_path
    assert_response :success

    # 2. 記事を作成（車と紐付け）
    post articles_path, params: {
      article: {
        url: "https://example.com/flow-test",
        title: "フローテスト記事",
        comment: "テスト用のコメント"
      },
      car_ids: [@car.id]
    }
    assert_redirected_to articles_path

    # 3. 一覧ページで記事が表示されることを確認
    follow_redirect!
    assert_match "フローテスト記事", response.body

    # 4. 車でフィルタリングして記事が表示されることを確認
    get articles_path(car_id: @car.id)
    assert_match "フローテスト記事", response.body

    # 5. 記事を削除
    article = Article.find_by(title: "フローテスト記事")
    delete article_path(article)
    assert_redirected_to articles_path

    # 6. 一覧ページで記事が削除されていることを確認
    follow_redirect!
    assert_no_match "フローテスト記事", response.body
  end

  # === 車詳細ページとの連携テスト ===

  test "車詳細ページから関連記事にアクセスできる" do
    # 車の詳細ページを確認
    get car_path(@car)
    assert_response :success

    # 記事一覧で車でフィルタリング
    get articles_path(car_id: @car.id)
    assert_response :success
    assert_match "ランドクルーザー試乗レビュー", response.body
  end
end
