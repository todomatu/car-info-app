# CLAUDE.md - 開発ルール

このファイルはClaude Codeがこのリポジトリで作業する際のガイドラインです。

## プロジェクト概要

- **アプリ名**: Car Info
- **フレームワーク**: Ruby on Rails 8.1
- **Ruby**: 3.4.7
- **データベース**: SQLite3
- **目的**: 車情報を管理する個人向けナレッジベース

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
└── design.md        # 設計書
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
- N+1クエリに注意

### モデル
```ruby
class ModelName < ApplicationRecord
  # 1. バリデーション
  validates :column, presence: true

  # 2. 定数
  CONSTANTS = %w[value1 value2].freeze

  # 3. スコープ
  scope :recent, -> { order(updated_at: :desc) }

  # 4. メソッド
  def method_name
  end
end
```

### コントローラー
```ruby
class ExamplesController < ApplicationController
  before_action :set_example, only: %i[show edit update destroy]

  def index
    @examples = Example.recent
  end

  private

  def set_example
    @example = Example.find(params[:id])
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

## 今後の拡張予定（参考）

- 検索・フィルタ機能
- タグ機能
- 画像添付
- エクスポート機能（CSV/PDF）
