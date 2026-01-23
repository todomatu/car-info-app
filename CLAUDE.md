# CLAUDE.md - 開発ルール

このファイルはClaude Codeがこのリポジトリで作業する際のガイドラインです。

## プロジェクト概要

- **アプリ名**: Car Info
- **フレームワーク**: Ruby on Rails 8.1
- **Ruby**: 3.4.7
- **データベース**: SQLite3
- **地図**: Leaflet.js (OpenStreetMap)
- **目的**: 車情報を管理する個人向けナレッジベース

## 主な機能

- **車の管理**: 車両情報の登録・編集・削除
- **グレード管理**: 車両ごとに複数グレードのスペックを管理
- **タグ・コメント**: スペック情報に信頼性タグと補足コメントを付与
- **記事保存**: 気になる記事をURLとコメント付きで保存
- **ロケーション管理**: 車が使用されている場所を地図上で管理し、記事を紐づけ

## データベース構造

### モデル一覧

| モデル | 説明 |
|--------|------|
| Car | 車両情報 |
| Grade | 車両のグレード（スペック管理の単位） |
| SpecValue | グレードごとのスペック値 |
| SpecTag | スペック値の信頼性タグ |
| SpecComment | スペック値への補足コメント |
| Article | 気になる記事 |
| Location | 車が使用されている場所 |
| CarLocation | 車とロケーションの中間テーブル |
| ArticleCar | 車と記事の中間テーブル |
| CarSpecMaster | スペック検索用マスターデータ |

### 主なリレーション

```
cars --< grades --< spec_values --< spec_tags
                              \--< spec_comments

cars >--< articles (via article_cars)
cars >--< locations (via car_locations)
locations --< articles
```

## よく使うコマンド

### サーバー起動
```bash
bin/rails server
# または
bin/rails s

# ポート指定
bin/rails server -p 3000
```

### データベース
```bash
# マイグレーション実行
bin/rails db:migrate

# データベース作成
bin/rails db:create

# データベースリセット
bin/rails db:reset

# シード実行
bin/rails db:seed
```

### コード生成
```bash
# モデル生成
bin/rails generate model ModelName column:type

# コントローラー生成
bin/rails generate controller ControllerName action1 action2

# マイグレーション生成
bin/rails generate migration AddColumnToTable column:type
```

### Rails コンソール
```bash
bin/rails console
# または
bin/rails c
```

### ルーティング確認
```bash
bin/rails routes
```

## ディレクトリ構造

```
app/
├── controllers/     # コントローラー
├── models/          # モデル
├── views/           # ビュー（ERB）
├── helpers/         # ビューヘルパー
├── services/        # サービスクラス
└── assets/
    └── stylesheets/ # CSS

config/
├── routes.rb        # ルーティング定義
├── database.yml     # DB設定
├── locales/         # 多言語化ファイル（ja.yml）
└── application.rb   # アプリ設定

db/
├── migrate/         # マイグレーションファイル
├── schema.rb        # 現在のスキーマ
└── seeds.rb         # シードデータ

docs/
├── design.md            # 設計書
├── development-plan.md  # 開発計画書
├── diary-theme-guide.md # UIデザインガイド
└── pinmap-refactoring-plan.md # ピンマップ改変計画
```

## コーディング規約

### 全般
- インデント: スペース2つ
- 文字コード: UTF-8
- 言語: 日本語UI（ビュー、ロケール）

### Ruby / Rails
- Rubyスタイルガイドに従う
- モデルにビジネスロジックを集約
- コントローラーは薄く保つ
- N+1クエリに注意（`includes`を活用）

### モデル
```ruby
class ModelName < ApplicationRecord
  # 1. アソシエーション
  belongs_to :parent
  has_many :children, dependent: :destroy

  # 2. バリデーション
  validates :column, presence: true

  # 3. 定数
  CONSTANTS = %w[value1 value2].freeze

  # 4. スコープ
  scope :recent, -> { order(created_at: :desc) }

  # 5. メソッド
  def method_name
  end
end
```

### コントローラー
```ruby
class ExamplesController < ApplicationController
  before_action :set_example, only: %i[show edit update destroy]

  def index
    @examples = Example.includes(:related).recent
  end

  private

  def set_example
    @example = Example.find(params.expect(:id))
  end

  def example_params
    params.require(:example).permit(:column1, :column2)
  end
end
```

### ビュー
- 共通パーツはパーシャル化（`_form.html.erb`など）
- 日本語テキストは`t()`でロケールファイルから取得
- CSSクラスはBEM風の命名（例: `.car-card`, `.car-card-header`）
- Leaflet.jsはCDNから読み込み（`content_for :head`を使用）

### ロケール（config/locales/ja.yml）
```yaml
ja:
  activerecord:
    models:
      model_name: モデル名
    attributes:
      model_name:
        column: カラム名
  controller_name:
    action_name:
      key: 値
```

## 設定

### タイムゾーン
- Asia/Tokyo

### デフォルトロケール
- 日本語（:ja）

## 外部ライブラリ

### フロントエンド
- **Leaflet.js**: 地図表示（CDN経由）
- **Kaminari**: ページネーション

### バックエンド
- **ActiveStorage**: 画像添付（将来用）

## テスト

### テストフレームワーク
- **RSpec**: テストフレームワーク
- **FactoryBot**: テストデータ生成
- **Capybara**: システムテスト（E2E）
- **Selenium WebDriver**: JSテスト用ブラウザドライバ

### テスト実行
```bash
# 全テスト実行
bundle exec rspec

# モデルテストのみ
bundle exec rspec spec/models

# システムテストのみ
bundle exec rspec spec/system

# 特定のファイル
bundle exec rspec spec/models/car_spec.rb
```

### CI環境でのシステムテスト
GitHub ActionsでChrome/Seleniumを使用したJSテストを実行するため、以下のワークフロー設定が必要:

```yaml
# .github/workflows/test.yml
name: Test

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest

    services:
      chrome:
        image: selenium/standalone-chrome:latest
        ports:
          - 4444:4444

    steps:
      - uses: actions/checkout@v4
      - uses: ruby/setup-ruby@v1
        with:
          bundler-cache: true

      - name: Setup database
        run: |
          bin/rails db:create
          bin/rails db:migrate

      - name: Run tests
        run: bundle exec rspec
        env:
          SELENIUM_REMOTE_URL: http://localhost:4444/wd/hub
```

## Rails 7+ / Turbo 注意事項

### 削除リンクの書き方（重要）
Rails 7以降でTurboが有効な場合、`link_to`に`method: :delete`を指定しても動作しない。

**❌ 非推奨（動作しない）:**
```erb
<%= link_to "削除", resource_path(resource), method: :delete %>
```

**✅ 推奨（button_toを使用）:**
```erb
<%= button_to "削除", resource_path(resource),
    method: :delete,
    data: { turbo_confirm: "削除しますか？" },
    class: "btn btn-danger",
    form: { style: "display: inline;" } %>
```

### 非推奨パターンの検出
コードレビュー時に以下のコマンドで`link_to method: :delete`パターンを検出:

```bash
grep -rn "link_to.*method: :delete" app/views/
```

このパターンが見つかった場合は、`button_to`に書き換えること。
