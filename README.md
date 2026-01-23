# Car Info

車情報を管理する個人向けナレッジベースアプリケーション

## 技術スタック

- **フレームワーク**: Ruby on Rails 8.1
- **Ruby**: 3.4.7
- **データベース**: SQLite3
- **地図**: Leaflet.js (OpenStreetMap)

## セットアップ

```bash
# 依存関係のインストール
bundle install

# データベースの作成・マイグレーション
bin/rails db:create db:migrate

# サーバー起動
bin/rails server
```

## 主な機能

- **車の管理**: 車両情報の登録・編集・削除
- **グレード管理**: 車両ごとに複数グレードのスペックを管理
- **タグ・コメント**: スペック情報に信頼性タグと補足コメントを付与
- **記事保存**: 気になる記事をURLとコメント付きで保存
- **ロケーション管理**: 車が使用されている場所を地図上で管理し、記事を紐づけ

## データベース ER図

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                    Car Info Database                                     │
└─────────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────┐         ┌─────────────────┐         ┌─────────────────┐
│      cars       │         │     grades      │         │   spec_values   │
├─────────────────┤         ├─────────────────┤         ├─────────────────┤
│ id (PK)         │──┐      │ id (PK)         │──┐      │ id (PK)         │
│ name            │  │      │ car_id (FK)     │  │      │ grade_id (FK)   │
│ maker           │  └─────<│ name            │  └─────<│ spec_key        │
│ year            │         │ model_code      │         │ spec_value      │
│ body_type       │         │ is_base_grade   │         │ created_at      │
│ quick_note      │         │ created_at      │         │ updated_at      │
│ detailed_note   │         │ updated_at      │         └────────┬────────┘
│ reference_url   │         └─────────────────┘                  │
│ rating          │                                              │
│ created_at      │         ┌─────────────────┐                  │
│ updated_at      │         │   spec_tags     │                  │
└────────┬────────┘         ├─────────────────┤                  │
         │                  │ id (PK)         │                  │
         │                  │ spec_value_id(FK)│<─────────────────┤
         │                  │ tag_type        │                  │
         │                  │ source_url      │                  │
         │                  │ created_at      │                  │
         │                  │ updated_at      │                  │
         │                  └─────────────────┘                  │
         │                                                       │
         │                  ┌─────────────────┐                  │
         │                  │  spec_comments  │                  │
         │                  ├─────────────────┤                  │
         │                  │ id (PK)         │                  │
         │                  │ spec_value_id(FK)│<─────────────────┘
         │                  │ content         │
         │                  │ created_at      │
         │                  │ updated_at      │
         │                  └─────────────────┘
         │
         │
         │    ┌─────────────────┐         ┌─────────────────┐
         │    │  article_cars   │         │    articles     │
         │    ├─────────────────┤         ├─────────────────┤
         ├───>│ id (PK)         │         │ id (PK)         │
         │    │ car_id (FK)     │────────>│ url             │
         │    │ article_id (FK) │         │ title           │
         │    │ created_at      │         │ comment         │
         │    │ updated_at      │         │ location_id(FK) │──┐
         │    └─────────────────┘         │ created_at      │  │
         │                                │ updated_at      │  │
         │                                └─────────────────┘  │
         │                                                     │
         │                                                     │
         │    ┌─────────────────┐         ┌─────────────────┐  │
         │    │  car_locations  │         │    locations    │  │
         │    ├─────────────────┤         ├─────────────────┤  │
         └───>│ id (PK)         │         │ id (PK)         │<─┘
              │ car_id (FK)     │────────>│ name            │
              │ location_id(FK) │         │ latitude        │
              │ created_at      │         │ longitude       │
              │ updated_at      │         │ description     │
              └─────────────────┘         │ created_at      │
                                          │ updated_at      │
                                          └─────────────────┘


┌─────────────────────┐
│  car_spec_masters   │  ※スタンドアロン（マスターデータ）
├─────────────────────┤
│ id (PK)             │
│ maker               │
│ name                │
│ model_year_start    │
│ model_year_end      │
│ generation          │
│ transmission_type   │
│ body_type           │
│ frame_type          │
│ engine_type         │
│ ... (他スペック)    │
│ created_at          │
│ updated_at          │
└─────────────────────┘
```

## リレーション概要

| 関係 | 説明 |
|------|------|
| `cars` → `grades` | 1対多（車は複数グレードを持つ） |
| `grades` → `spec_values` | 1対多（グレードは複数スペック値を持つ） |
| `spec_values` → `spec_tags` | 1対多（スペック値に複数タグ） |
| `spec_values` → `spec_comments` | 1対多（スペック値に複数コメント） |
| `cars` ↔ `articles` | 多対多（中間: `article_cars`） |
| `cars` ↔ `locations` | 多対多（中間: `car_locations`） |
| `locations` → `articles` | 1対多（ロケーションに複数記事を紐づけ） |
| `car_spec_masters` | 独立（スペック検索用マスターデータ） |

## ディレクトリ構成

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
└── locales/         # 多言語化ファイル（ja.yml）

db/
├── migrate/         # マイグレーションファイル
├── schema.rb        # 現在のスキーマ
└── seeds.rb         # シードデータ

docs/
├── development-plan.md  # 開発計画書
├── design.md            # 設計書
└── diary-theme-guide.md # UIデザインガイド
```

## ライセンス

Private
