require "test_helper"

class ArticleTest < ActiveSupport::TestCase
  # === バリデーションテスト ===

  test "有効な記事を作成できる" do
    article = Article.new(
      url: "https://example.com/article",
      title: "テスト記事",
      comment: "これはテストコメントです"
    )
    assert article.valid?
  end

  test "urlがない場合は無効" do
    article = Article.new(title: "タイトル")
    assert_not article.valid?
    assert article.errors[:url].any?
  end

  test "urlが無効な形式の場合は無効" do
    # URI::DEFAULT_PARSER.make_regexpは比較的緩い検証のため、
    # 明らかに無効なURLのみテスト
    article = Article.new(url: "not-a-url")
    assert_not article.valid?
    assert article.errors[:url].any?
  end

  test "urlが有効な形式の場合は有効" do
    valid_urls = [
      "http://example.com",
      "https://example.com",
      "https://example.com/path/to/article",
      "https://example.com/article?id=123"
    ]

    valid_urls.each do |url|
      article = Article.new(url: url)
      assert article.valid?, "URL '#{url}' should be valid"
    end
  end

  test "titleはオプション" do
    article = Article.new(url: "https://example.com")
    assert article.valid?
  end

  test "commentはオプション" do
    article = Article.new(url: "https://example.com")
    assert article.valid?
  end

  # === 関連テスト ===

  test "記事は複数の車と紐付けられる" do
    article = articles(:landcruiser_review)
    assert article.cars.any?
    assert_includes article.cars.map(&:name), "ランドクルーザー"
  end

  test "記事はarticle_carsを通じて車と関連付けられる" do
    article = articles(:landcruiser_review)
    assert article.article_cars.any?
  end

  test "記事を削除するとarticle_carsも削除される" do
    article = articles(:landcruiser_review)
    article_cars_count = article.article_cars.count

    assert_difference "ArticleCar.count", -article_cars_count do
      article.destroy
    end
  end

  test "記事を削除しても車は削除されない" do
    article = articles(:landcruiser_review)
    car_id = article.cars.first.id

    article.destroy

    assert Car.exists?(car_id)
  end

  # === スコープテスト ===

  test "recentスコープはcreated_atの降順で返す" do
    articles = Article.recent
    if articles.count >= 2
      assert articles.first.created_at >= articles.last.created_at
    end
  end

  test "for_carスコープは指定された車の記事のみ返す" do
    car = cars(:toyota_landcruiser)
    articles = Article.for_car(car.id)

    assert articles.all? { |a| a.cars.include?(car) }
  end

  test "for_carスコープは関連のない記事を返さない" do
    car = cars(:honda_civic)  # civicには記事が紐付いていない
    articles = Article.for_car(car.id)

    assert articles.empty?
  end
end
