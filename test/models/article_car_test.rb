require "test_helper"

class ArticleCarTest < ActiveSupport::TestCase
  # === バリデーションテスト ===

  test "有効な記事-車の紐付けを作成できる" do
    article = articles(:ev_trend)
    car = cars(:honda_civic)

    article_car = ArticleCar.new(article: article, car: car)
    assert article_car.valid?
  end

  test "articleがない場合は無効" do
    car = cars(:honda_civic)
    article_car = ArticleCar.new(car: car)
    assert_not article_car.valid?
    assert article_car.errors[:article].any?
  end

  test "carがない場合は無効" do
    article = articles(:ev_trend)
    article_car = ArticleCar.new(article: article)
    assert_not article_car.valid?
    assert article_car.errors[:car].any?
  end

  test "同じarticleとcarの組み合わせは重複不可" do
    existing = article_cars(:landcruiser_review_link)

    duplicate = ArticleCar.new(
      article: existing.article,
      car: existing.car
    )
    assert_not duplicate.valid?
    assert duplicate.errors[:article_id].any?
  end

  test "同じarticleでも異なるcarなら有効" do
    article = articles(:landcruiser_review)
    car = cars(:honda_civic)

    article_car = ArticleCar.new(article: article, car: car)
    assert article_car.valid?
  end

  test "同じcarでも異なるarticleなら有効" do
    article = articles(:ev_trend)
    car = cars(:toyota_landcruiser)

    article_car = ArticleCar.new(article: article, car: car)
    assert article_car.valid?
  end

  # === 関連テスト ===

  test "記事に属する" do
    article_car = article_cars(:landcruiser_review_link)
    assert_equal "ランドクルーザー試乗レビュー", article_car.article.title
  end

  test "車に属する" do
    article_car = article_cars(:landcruiser_review_link)
    assert_equal "ランドクルーザー", article_car.car.name
  end

  # === カスケード削除テスト ===

  test "記事を削除するとarticle_carも削除される" do
    article = articles(:landcruiser_review)
    article_car_id = article_cars(:landcruiser_review_link).id

    article.destroy

    assert_nil ArticleCar.find_by(id: article_car_id)
  end

  test "車を削除するとarticle_carも削除される" do
    car = cars(:toyota_landcruiser)
    article_car_id = article_cars(:landcruiser_review_link).id

    car.destroy

    assert_nil ArticleCar.find_by(id: article_car_id)
  end

  # === 多対多関連のテスト ===

  test "1つの記事に複数の車を紐付けられる" do
    article = articles(:ev_trend)

    ArticleCar.create!(article: article, car: cars(:toyota_landcruiser))
    ArticleCar.create!(article: article, car: cars(:honda_civic))

    assert_equal 2, article.cars.count
  end

  test "1つの車に複数の記事を紐付けられる" do
    car = cars(:honda_civic)

    ArticleCar.create!(article: articles(:ev_trend), car: car)
    ArticleCar.create!(article: articles(:landcruiser_review), car: car)

    assert_equal 2, car.articles.count
  end
end
