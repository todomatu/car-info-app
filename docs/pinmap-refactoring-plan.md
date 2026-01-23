# ピンマップ機能改変計画

**ステータス: 完了** (2026-01-22)

## 概要

ピンマップ機能の目的を変更します。

### 変更前の目的
- 車を使用していく場所を記録する（ディーラー、サーキット、ガレージなど）

### 変更後の目的
- **その車が使用されている場所**を記録する
- 記事を紐づけてポイントする機能

## 現在のデータベース構造

```
locations
├── id
├── name
├── latitude
├── longitude
├── location_type  ← 削除予定
├── description
└── timestamps

car_locations (中間テーブル)
├── id
├── car_id
├── location_id
├── visited_date   ← 要検討
├── notes          ← 要検討
└── timestamps

articles
├── id
├── url
├── title
├── comment
└── timestamps

article_cars (中間テーブル)
├── id
├── article_id
├── car_id
└── timestamps
```

## 変更後のデータベース構造

```
locations
├── id
├── name
├── latitude
├── longitude
├── description    ← コメントとして使用
└── timestamps

car_locations (中間テーブル - 変更なし)
├── id
├── car_id
├── location_id
└── timestamps

articles
├── id
├── url
├── title
├── comment
├── location_id    ← 新規追加（nullable）
└── timestamps

article_cars (中間テーブル - 変更なし)
├── id
├── article_id
├── car_id
└── timestamps
```

## ER図（変更後）

```
┌─────────────────┐         ┌─────────────────┐
│      cars       │         │   car_locations │
├─────────────────┤         ├─────────────────┤
│ id (PK)         │──┐      │ id (PK)         │
│ name            │  │      │ car_id (FK)     │◀──┘
│ maker           │  └─────>│ location_id (FK)│────┐
│ ...             │         └─────────────────┘    │
└─────────────────┘                                │
                                                   │
                   ┌───────────────────────────────┘
                   │
                   ▼
┌─────────────────┐         ┌─────────────────┐
│   locations     │         │    articles     │
├─────────────────┤         ├─────────────────┤
│ id (PK)         │◀────────│ location_id(FK) │  ← 1対多
│ name            │         │ id (PK)         │
│ latitude        │         │ url             │
│ longitude       │         │ title           │
│ description     │         │ comment         │
│ timestamps      │         │ timestamps      │
└─────────────────┘         └─────────────────┘
                                    │
                                    │
                   ┌────────────────┘
                   ▼
         ┌─────────────────┐
         │  article_cars   │
         ├─────────────────┤
         │ id (PK)         │
         │ article_id (FK) │
         │ car_id (FK)     │─────> cars
         └─────────────────┘
```

## リレーション概要（変更後）

| 関係 | 説明 |
|------|------|
| `cars` ↔ `locations` | 多対多（中間: `car_locations`） |
| `locations` → `articles` | **1対多（1つのlocationに複数のarticles）** |
| `cars` ↔ `articles` | 多対多（中間: `article_cars`）※既存 |

---

## 実装段階

### 段階1: データベースマイグレーション

**作業内容:**
1. `locations`テーブルから`location_type`カラムを削除
2. `articles`テーブルに`location_id`カラムを追加（nullable）
3. `car_locations`テーブルから`visited_date`と`notes`カラムを削除

**マイグレーションファイル:**
```ruby
# db/migrate/YYYYMMDDHHMMSS_refactor_pinmap_structure.rb
class RefactorPinmapStructure < ActiveRecord::Migration[8.1]
  def change
    # locationsからlocation_typeを削除
    remove_column :locations, :location_type, :string

    # car_locationsから不要カラムを削除
    remove_column :car_locations, :visited_date, :datetime
    remove_column :car_locations, :notes, :text

    # articlesにlocation_idを追加
    add_reference :articles, :location, null: true, foreign_key: true
  end
end
```

**確認ポイント:**
- [ ] 既存データのバックアップ
- [ ] マイグレーション実行
- [ ] schema.rb の確認

---

### 段階2: モデル更新

**作業内容:**

#### 2-1. Location モデル
```ruby
# app/models/location.rb
class Location < ApplicationRecord
  has_many :car_locations, dependent: :destroy
  has_many :cars, through: :car_locations
  has_many :articles, dependent: :nullify  # 新規追加

  # LOCATION_TYPES定数を削除
  # location_typeバリデーションを削除

  validates :name, presence: true
  validates :latitude, presence: true, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }

  scope :recent, -> { order(created_at: :desc) }
  # by_typeスコープを削除
end
```

#### 2-2. Article モデル
```ruby
# app/models/article.rb
class Article < ApplicationRecord
  belongs_to :location, optional: true  # 新規追加
  has_many :article_cars, dependent: :destroy
  has_many :cars, through: :article_cars

  validates :url, presence: true
  validates :url, format: { with: URI::DEFAULT_PARSER.make_regexp, message: "は有効なURLを入力してください" }

  scope :recent, -> { order(created_at: :desc) }
  scope :for_car, ->(car_id) { joins(:article_cars).where(article_cars: { car_id: car_id }) }
  scope :for_location, ->(location_id) { where(location_id: location_id) }  # 新規追加
end
```

#### 2-3. CarLocation モデル
```ruby
# app/models/car_location.rb
class CarLocation < ApplicationRecord
  belongs_to :car
  belongs_to :location

  validates :car_id, presence: true
  validates :location_id, presence: true
  validates :car_id, uniqueness: { scope: :location_id }

  # visited_date関連のスコープを削除
end
```

**確認ポイント:**
- [ ] 各モデルの更新完了
- [ ] rails console でリレーション確認

---

### 段階3: コントローラー更新

**作業内容:**

#### 3-1. LocationsController
```ruby
# app/controllers/locations_controller.rb
# 変更点:
# - location_type関連のフィルタリング削除
# - showアクションで関連articles取得
# - Strong Parametersからlocation_type削除
```

#### 3-2. ArticlesController（既存を拡張）
```ruby
# app/controllers/articles_controller.rb
# 変更点:
# - location_idをStrong Parametersに追加
# - ロケーションから記事追加できるようにアクション追加
```

**確認ポイント:**
- [ ] 各コントローラーの更新完了
- [ ] ルーティング確認

---

### 段階4: ビュー更新

**作業内容:**

#### 4-1. locations/index.html.erb
- location_typeフィルターを削除
- マーカーの色分けロジックを削除（または車の種類で色分け）
- サイドバーから記事リンクを表示

#### 4-2. locations/_form.html.erb
- location_typeフィールドを削除

#### 4-3. locations/show.html.erb
- location_typeバッジを削除
- visited_date/notes表示を削除
- 関連記事一覧を表示
- 記事追加ボタンを追加

#### 4-4. locations/new.html.erb & edit.html.erb
- location_type関連UIを削除

#### 4-5. articles関連ビュー
- location選択ドロップダウンを追加（任意）

**確認ポイント:**
- [ ] 各ビューの更新完了
- [ ] UI動作確認

---

### 段階5: ロケール更新

**作業内容:**

```yaml
# config/locales/ja.yml
# 削除:
# - location_types セクション全体
# - location.location_type 属性

# 追加:
# - articles関連の新しい翻訳
```

**確認ポイント:**
- [ ] ja.yml更新完了
- [ ] 翻訳漏れがないか確認

---

### 段階6: テストとクリーンアップ

**作業内容:**
1. 全機能の動作確認
   - ロケーション一覧表示
   - ロケーション作成/編集/削除
   - 記事の紐づけ
   - 地図上のマーカー表示
2. 不要ファイル/コードの削除
3. README.md ER図更新

**確認ポイント:**
- [ ] 全機能動作確認完了
- [ ] エラーなし
- [ ] ドキュメント更新完了

---

## 補足事項

### descriptionカラムの扱い
`locations.description`は「ピンへのコメント」として活用します。記事がなくてもdescriptionだけでロケーションを保存できます。

### 既存データへの影響
- `location_type`の値は失われます
- `car_locations`の`visited_date`と`notes`の値は失われます
- 必要であれば事前にデータをバックアップしてください

### 記事の紐づけ方法
- ロケーション詳細画面から「記事を追加」ボタンで新規作成
- 既存記事をロケーションに紐づけることも可能

---

## 実行順序まとめ

1. **段階1**: DBマイグレーション → 停止・確認
2. **段階2**: モデル更新 → 停止・確認
3. **段階3**: コントローラー更新 → 停止・確認
4. **段階4**: ビュー更新 → 停止・確認
5. **段階5**: ロケール更新 → 停止・確認
6. **段階6**: テスト・クリーンアップ → 完了
