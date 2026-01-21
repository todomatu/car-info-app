ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # すべてのテストでフィクスチャを使用可能にする
    fixtures :all

    # 並列テスト実行の設定
    parallelize(workers: :number_of_processors)

    # テストヘルパーメソッドをここに追加
  end
end
