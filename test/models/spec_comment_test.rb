require "test_helper"

class SpecCommentTest < ActiveSupport::TestCase
  # === バリデーションテスト ===

  test "有効なコメントを作成できる" do
    spec_value = spec_values(:gt_r_drive_system)
    comment = SpecComment.new(
      spec_value: spec_value,
      content: "アテーサE-TSシステムを採用"
    )
    assert comment.valid?
  end

  test "contentがない場合は無効" do
    spec_value = spec_values(:gt_r_drive_system)
    comment = SpecComment.new(spec_value: spec_value, content: nil)
    assert_not comment.valid?
    assert comment.errors[:content].any?
  end

  test "contentが空文字の場合は無効" do
    spec_value = spec_values(:gt_r_drive_system)
    comment = SpecComment.new(spec_value: spec_value, content: "")
    assert_not comment.valid?
    assert comment.errors[:content].any?
  end

  test "spec_valueがない場合は無効" do
    comment = SpecComment.new(content: "テストコメント")
    assert_not comment.valid?
    assert comment.errors[:spec_value].any?
  end

  # === 関連テスト ===

  test "コメントはスペック値に属する" do
    comment = spec_comments(:landcruiser_engine_comment)
    assert_equal "engine_type", comment.spec_value.spec_key
    assert_equal "V6ツインターボ", comment.spec_value.spec_value
  end

  test "同じスペック値に複数のコメントを追加できる" do
    spec_value = spec_values(:landcruiser_engine)
    initial_count = spec_value.spec_comments.count

    spec_value.spec_comments.create!(content: "追加コメント1")
    spec_value.spec_comments.create!(content: "追加コメント2")

    assert_equal initial_count + 2, spec_value.spec_comments.count
  end

  # === カスケード削除テスト ===

  test "スペック値を削除するとコメントも削除される" do
    spec_value = spec_values(:landcruiser_engine)
    comment_id = spec_comments(:landcruiser_engine_comment).id

    spec_value.destroy

    assert_nil SpecComment.find_by(id: comment_id)
  end

  test "グレードを削除するとコメントも削除される" do
    grade = grades(:landcruiser_base)
    comment_id = spec_comments(:landcruiser_engine_comment).id

    grade.destroy

    assert_nil SpecComment.find_by(id: comment_id)
  end
end
