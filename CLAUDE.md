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
