require "test_helper"

class SpecTagTest < ActiveSupport::TestCase
  # === バリデーションテスト ===

  test "有効なタグを作成できる" do
    spec_value = spec_values(:civic_horsepower)
    tag = SpecTag.new(
      spec_value: spec_value,
      tag_type: "official",
      source_url: "https://honda.co.jp"
    )
    assert tag.valid?
  end

  test "tag_typeがない場合は無効" do
    spec_value = spec_values(:civic_horsepower)
    tag = SpecTag.new(spec_value: spec_value, tag_type: nil)
    assert_not tag.valid?
    assert tag.errors[:tag_type].any?
  end

  test "tag_typeがTAG_TYPESに含まれない場合は無効" do
    spec_value = spec_values(:civic_horsepower)
    tag = SpecTag.new(spec_value: spec_value, tag_type: "invalid_type")
    assert_not tag.valid?
    assert tag.errors[:tag_type].any?
  end

  test "有効なtag_typeなら有効" do
    spec_value = spec_values(:civic_horsepower)
    SpecTag::TAG_TYPES.each do |type|
      tag = SpecTag.new(spec_value: spec_value, tag_type: type)
      assert tag.valid?, "tag_type '#{type}' should be valid"
    end
  end

  test "source_urlはオプション" do
    spec_value = spec_values(:civic_horsepower)
    tag = SpecTag.new(spec_value: spec_value, tag_type: "unofficial")
    assert tag.valid?
  end

  # === 関連テスト ===

  test "タグはスペック値に属する" do
    tag = spec_tags(:landcruiser_engine_official)
    assert_equal "engine_type", tag.spec_value.spec_key
  end

  # === 定数テスト ===

  test "TAG_TYPESが定義されている" do
    assert_equal %w[official unofficial article prediction ai_research], SpecTag::TAG_TYPES
    assert SpecTag::TAG_TYPES.frozen?
  end

  test "TAG_LABELSが定義されている" do
    assert_equal "公式情報", SpecTag::TAG_LABELS["official"]
    assert_equal "非公式情報", SpecTag::TAG_LABELS["unofficial"]
    assert_equal "記事情報", SpecTag::TAG_LABELS["article"]
    assert_equal "予測情報", SpecTag::TAG_LABELS["prediction"]
    assert_equal "AI調べ", SpecTag::TAG_LABELS["ai_research"]
    assert SpecTag::TAG_LABELS.frozen?
  end

  # === メソッドテスト ===

  test "labelメソッドが正しいラベルを返す" do
    official_tag = spec_tags(:landcruiser_engine_official)
    assert_equal "公式情報", official_tag.label

    article_tag = spec_tags(:landcruiser_displacement_article)
    assert_equal "記事情報", article_tag.label

    unofficial_tag = spec_tags(:civic_engine_unofficial)
    assert_equal "非公式情報", unofficial_tag.label

    ai_tag = spec_tags(:gt_r_horsepower_ai)
    assert_equal "AI調べ", ai_tag.label

    prediction_tag = spec_tags(:gt_r_drive_prediction)
    assert_equal "予測情報", prediction_tag.label
  end

  # === カスケード削除テスト ===

  test "スペック値を削除するとタグも削除される" do
    spec_value = spec_values(:landcruiser_engine)
    tag_id = spec_tags(:landcruiser_engine_official).id

    spec_value.destroy

    assert_nil SpecTag.find_by(id: tag_id)
  end
end
