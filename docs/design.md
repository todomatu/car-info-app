# Car Info 設計書

## 概要

車について調べた情報を整理・蓄積するための個人向けナレッジベースアプリケーション。

### ターゲットユーザー
- 車について調べる習慣のある個人ユーザー

### 解決する課題
- 異なる車種について調べた情報を忘れてしまう問題を解決

### 提供する価値
- 調べた情報を車ごとに整理し、いつでも見返せる
- グレード別のスペック情報を詳細に管理できる
- 気になる記事を保存し、車やロケーションと紐づけできる
- 車が使用されている場所を地図上で可視化できる

---

## 機能仕様

### 機能一覧

#### 車管理機能

| No | 機能名 | 説明 | エンドポイント |
|----|--------|------|----------------|
| 1 | 車一覧表示 | 登録した車を更新日順で一覧表示 | GET / , GET /cars |
| 2 | 車詳細表示 | 車の全情報を詳細表示 | GET /cars/:id |
| 3 | 車新規登録 | 新しい車情報を登録 | GET /cars/new, POST /cars |
| 4 | 車情報編集 | 既存の車情報を編集・追記 | GET /cars/:id/edit, PATCH /cars/:id |
| 5 | 車情報削除 | 不要な車情報を削除 | DELETE /cars/:id |

#### グレード管理機能

| No | 機能名 | 説明 | エンドポイント |
|----|--------|------|----------------|
| 6 | グレード追加 | 車にグレード情報を追加 | GET /cars/:car_id/grades/new, POST /cars/:car_id/grades |
| 7 | グレード編集 | グレード情報を編集 | GET /cars/:car_id/grades/:id/edit, PATCH /cars/:car_id/grades/:id |
| 8 | グレード削除 | グレード情報を削除 | DELETE /cars/:car_id/grades/:id |
| 9 | スペック値管理 | グレードのスペック値を登録・編集 | グレード編集画面内 |
| 10 | タグ付け | スペック値に信頼性タグを付与 | スペック値編集時 |
| 11 | コメント追加 | スペック値に補足コメントを追加 | スペック値編集時 |

#### 記事管理機能

| No | 機能名 | 説明 | エンドポイント |
|----|--------|------|----------------|
| 12 | 記事一覧表示 | 保存した記事を一覧表示 | GET /articles |
| 13 | 記事追加 | 新しい記事を保存 | POST /articles |
| 14 | 記事削除 | 保存した記事を削除 | DELETE /articles/:id |
| 15 | 車フィルタリング | 特定の車に紐づく記事を表示 | GET /articles?car_id=:id |
| 16 | ロケーションフィルタリング | 特定のロケーションに紐づく記事を表示 | GET /articles?location_id=:id |

#### ロケーション管理機能

| No | 機能名 | 説明 | エンドポイント |
|----|--------|------|----------------|
| 17 | ロケーション一覧（地図） | 登録したロケーションを地図上に表示 | GET /locations |
| 18 | ロケーション詳細 | ロケーションの詳細情報と関連記事を表示 | GET /locations/:id |
| 19 | ロケーション追加 | 新しいロケーションを登録 | GET /locations/new, POST /locations |
| 20 | ロケーション編集 | ロケーション情報を編集 | GET /locations/:id/edit, PATCH /locations/:id |
| 21 | ロケーション削除 | ロケーションを削除 | DELETE /locations/:id |
| 22 | 地図クリックで座標取得 | 地図クリックで緯度経度を取得して登録画面へ | 地図画面から |
| 23 | 記事紐づけ | ロケーションに記事を紐づけ | ロケーション詳細画面から |

---

## 構造仕様

### ER図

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

### リレーション概要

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

---

### テーブル定義

#### cars テーブル

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| name | string | NO | 車名（必須） |
| maker | string | YES | メーカー名 |
| year | integer | YES | 年式 |
| body_type | string | YES | ボディタイプ |
| quick_note | text | YES | クイックメモ |
| detailed_note | text | YES | 詳細メモ |
| reference_url | string | YES | 参考URL |
| rating | integer | YES | 評価（1〜5） |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

#### grades テーブル

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| car_id | integer | NO | 車ID（FK） |
| name | string | NO | グレード名 |
| model_code | string | YES | 型式 |
| is_base_grade | boolean | YES | 基本グレードフラグ |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

#### spec_values テーブル

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| grade_id | integer | NO | グレードID（FK） |
| spec_key | string | NO | スペック項目名 |
| spec_value | text | YES | スペック値 |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

#### spec_tags テーブル

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| spec_value_id | integer | NO | スペック値ID（FK） |
| tag_type | string | NO | タグ種別 |
| source_url | string | YES | ソースURL |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

**tag_type の選択肢:**
- official（公式情報）
- unofficial（非公式情報）
- article（記事情報）
- prediction（予測情報）
- ai_research（AI調べ）

#### spec_comments テーブル

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| spec_value_id | integer | NO | スペック値ID（FK） |
| content | text | NO | コメント内容 |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

#### articles テーブル

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| url | string | NO | 記事URL（必須） |
| title | string | YES | タイトル |
| comment | text | YES | コメント |
| location_id | integer | YES | ロケーションID（FK） |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

#### article_cars テーブル（中間テーブル）

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| article_id | integer | NO | 記事ID（FK） |
| car_id | integer | NO | 車ID（FK） |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

#### locations テーブル

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| name | string | NO | ロケーション名（必須） |
| latitude | decimal | NO | 緯度（必須） |
| longitude | decimal | NO | 経度（必須） |
| description | text | YES | コメント |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

#### car_locations テーブル（中間テーブル）

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| car_id | integer | NO | 車ID（FK） |
| location_id | integer | NO | ロケーションID（FK） |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

#### car_spec_masters テーブル（マスターデータ）

| カラム名 | データ型 | NULL | 説明 |
|----------|----------|------|------|
| id | integer | NO | 主キー |
| maker | string | YES | メーカー |
| name | string | YES | 車名 |
| model_year_start | integer | YES | 生産開始年 |
| model_year_end | integer | YES | 生産終了年 |
| generation | string | YES | 世代 |
| transmission_type | string | YES | トランスミッション |
| body_type | string | YES | ボディタイプ |
| frame_type | string | YES | フレーム形式 |
| engine_type | string | YES | エンジン形式 |
| suspension_type | string | YES | サスペンション形式 |
| drive_system | string | YES | 駆動輪 |
| has_diff_lock | string | YES | デフロック |
| displacement | string | YES | 排気量 |
| horsepower | string | YES | 馬力 |
| fuel_type | string | YES | 使用燃料 |
| fuel_efficiency | string | YES | 燃費 |
| torque_specs | string | YES | トルク特性 |
| length_mm | integer | YES | 全長 (mm) |
| width_mm | integer | YES | 全幅 (mm) |
| height_mm | integer | YES | 全高 (mm) |
| wheelbase_mm | integer | YES | ホイールベース (mm) |
| ground_clearance_mm | integer | YES | 最低地上高 (mm) |
| brake_type | string | YES | ブレーキ形式 |
| tire_size | string | YES | タイヤサイズ |
| safety_features | text | YES | 安全装備 |
| created_at | datetime | NO | 登録日時 |
| updated_at | datetime | NO | 更新日時 |

---

## UI仕様

### 画面一覧

| 画面名 | パス | 説明 |
|--------|------|------|
| 車一覧 | / , /cars | マイコレクション（カード形式） |
| 車詳細 | /cars/:id | 車の全情報表示、グレード・スペック表示 |
| 車新規登録 | /cars/new | 車情報入力フォーム |
| 車編集 | /cars/:id/edit | 車情報編集フォーム |
| グレード新規 | /cars/:car_id/grades/new | グレード追加フォーム |
| グレード編集 | /cars/:car_id/grades/:id/edit | グレード・スペック編集フォーム |
| 記事一覧 | /articles | 保存記事一覧、フィルタリング |
| ロケーション一覧（地図） | /locations | Leaflet.js地図表示 |
| ロケーション詳細 | /locations/:id | ロケーション情報、関連記事、地図 |
| ロケーション新規 | /locations/new | ロケーション登録フォーム |
| ロケーション編集 | /locations/:id/edit | ロケーション編集フォーム |

### デザインテーマ

「日記帳」をモチーフにした温かみのあるデザイン。
詳細は `docs/diary-theme-guide.md` を参照。

---

## 技術仕様

### フレームワーク・ライブラリ

| 項目 | 技術 |
|------|------|
| バックエンド | Ruby on Rails 8.1 |
| Ruby | 3.4.7 |
| データベース | SQLite3 |
| 地図表示 | Leaflet.js (CDN) |
| 地図タイル | OpenStreetMap |
| ページネーション | Kaminari |
| 画像添付 | ActiveStorage |

### 外部連携

- **OpenStreetMap**: 地図タイル提供（無料、帰属表示必須）

---

## バリデーションルール

### Car

| カラム | ルール |
|--------|--------|
| name | 必須 |
| year | 1901〜2100の範囲（NULL許可） |
| rating | 1〜5の範囲（NULL許可） |

### Grade

| カラム | ルール |
|--------|--------|
| name | 必須 |
| car_id | 必須 |

### Article

| カラム | ルール |
|--------|--------|
| url | 必須、有効なURL形式 |

### Location

| カラム | ルール |
|--------|--------|
| name | 必須 |
| latitude | 必須、-90〜90の範囲 |
| longitude | 必須、-180〜180の範囲 |

---

## スコープ一覧

### Car
- `recent`: 更新日時の降順でソート
- `by_maker(maker)`: 指定メーカーでフィルタ

### Article
- `recent`: 登録日時の降順でソート
- `for_car(car_id)`: 指定車に紐づく記事
- `for_location(location_id)`: 指定ロケーションに紐づく記事

### Location
- `recent`: 登録日時の降順でソート
