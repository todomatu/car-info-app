# Car Info アプリケーション改変計画書

> **✅ 実装完了**
>
> この計画書に記載された Phase 1〜6 はすべて実装済みです。
> 今後の開発では、以下の個別ドキュメントを参照してください：
>
> - **デザイン/UI:** [`docs/diary-theme-guide.md`](./diary-theme-guide.md)
> - **基本設計:** [`docs/design.md`](./design.md)
>
> このファイルは開発履歴・参考資料として保持しています。

作成日: 2026-01-21
最終更新: 2026-01-22
ステータス: **全フェーズ実装完了**

---

## 目次

1. [概要](#概要)
2. [現状分析](#現状分析)
3. [Phase 1: データベース構造変更（グレード機能）](#phase-1-データベース構造変更グレード機能)
4. [Phase 2: デザインUI大幅変更](#phase-2-デザインui大幅変更)
5. [Phase 3: タグ・コメント機能](#phase-3-タグコメント機能)
6. [Phase 4: 記事保存機能](#phase-4-記事保存機能)
7. [Phase 5: AI情報補足機能](#phase-5-ai情報補足機能)
8. [Phase 6: 地図ピンマップ機能](#phase-6-地図ピンマップ機能)
9. [実装順序と依存関係](#実装順序と依存関係)
10. [必要な外部リソース](#必要な外部リソース)

---

## 概要

### 改変の目的
- ゲーム内の日記を読むようなUIへの大幅変更
- グレード別のスペック管理機能の追加
- 情報の信頼性を示すタグ機能
- AI による情報補足機能
- 地図上でのピン留め機能

### 決定事項（事前確認済み）
| 項目 | 決定内容 |
|------|----------|
| グレード管理 | ハイブリッド（3層構造: 車 + グレード + スペック） |
| 地図ライブラリ | Leaflet（無料OSS） |
| AI補足機能 | Claude API直接利用 |
| 背景画像 | フリー素材を使用（推奨サイト提案） |
| コメント対象 | 全スペック項目 |
| 計画粒度 | 細かく分割 |
| 優先機能 | グレード機能 → UI変更 → タグ・コメント |

---

## 現状分析

### 現在のデータベース構造
```
cars テーブル（単一テーブル）
├── id, name, maker, year, body_type
├── スペック: frame_type, engine_type, displacement, horsepower, ...
├── サイズ: length_mm, width_mm, height_mm, wheelbase_mm, ground_clearance_mm
├── メモ: quick_note, detailed_note
├── その他: reference_url, rating
└── タイムスタンプ: created_at, updated_at
```

### 現在のUI構造
- 図鑑・スクラップブック風デザイン
- カード形式の一覧表示
- 単一ページの詳細表示

### 課題
1. 同じ車名でもグレードによってスペックが異なるケースに対応できない
2. 情報の出典・信頼性が不明
3. 各スペックに対する補足説明ができない
4. 情報収集を支援する機能がない

---

## Phase 1: データベース構造変更（グレード機能）

### 概要
現在の単一テーブル構造を3層構造に変更し、同一車種の複数グレードを管理できるようにする。

### 新しいER図
```
┌─────────────────┐      ┌─────────────────┐      ┌─────────────────┐
│      cars       │      │     grades      │      │   spec_values   │
├─────────────────┤      ├─────────────────┤      ├─────────────────┤
│ id (PK)         │──┐   │ id (PK)         │──┐   │ id (PK)         │
│ name            │  │   │ car_id (FK)     │  │   │ grade_id (FK)   │
│ maker           │  └──<│ name            │  └──<│ spec_key        │
│ year            │      │ model_code      │      │ spec_value      │
│ body_type       │      │ is_base_grade   │      │ created_at      │
│ quick_note      │      │ created_at      │      │ updated_at      │
│ detailed_note   │      │ updated_at      │      └─────────────────┘
│ reference_url   │      └─────────────────┘
│ rating          │
│ created_at      │
│ updated_at      │
└─────────────────┘
```

### Step 1-1: Gradeモデルの作成
**ファイル**: `app/models/grade.rb`, マイグレーション

```bash
bin/rails generate model Grade car:references name:string model_code:string is_base_grade:boolean
```

**作成内容**:
```ruby
# app/models/grade.rb
class Grade < ApplicationRecord
  belongs_to :car
  has_many :spec_values, dependent: :destroy

  validates :name, presence: true

  scope :base_grades, -> { where(is_base_grade: true) }
  scope :recent, -> { order(updated_at: :desc) }
end
```

### Step 1-2: SpecValueモデルの作成
**ファイル**: `app/models/spec_value.rb`, マイグレーション

```bash
bin/rails generate model SpecValue grade:references spec_key:string spec_value:text
```

**作成内容**:
```ruby
# app/models/spec_value.rb
class SpecValue < ApplicationRecord
  belongs_to :grade

  # スペック項目の定義
  SPEC_KEYS = %w[
    frame_type engine_type suspension_type drive_system has_diff_lock
    displacement horsepower fuel_type fuel_efficiency torque_specs
    length_mm width_mm height_mm wheelbase_mm ground_clearance_mm
    brake_type tire_size safety_features
  ].freeze

  validates :spec_key, presence: true, inclusion: { in: SPEC_KEYS }
  validates :grade_id, uniqueness: { scope: :spec_key }
end
```

### Step 1-3: Carモデルの関連付け更新
**ファイル**: `app/models/car.rb`

**変更内容**:
```ruby
class Car < ApplicationRecord
  has_many :grades, dependent: :destroy
  has_many :spec_values, through: :grades

  # 既存の定数は維持
  # BODY_TYPES, DRIVE_SYSTEMS, FUEL_TYPES, SAFETY_FEATURES

  accepts_nested_attributes_for :grades, allow_destroy: true
end
```

### Step 1-4: データ移行マイグレーション
**ファイル**: `db/migrate/xxx_migrate_car_specs_to_grades.rb`

**処理内容**:
1. 既存の各carレコードに対して「基本グレード」を自動作成
2. carテーブルのスペックカラムの値をspec_valuesに移行
3. 移行完了確認後、carテーブルから旧スペックカラムを削除

```ruby
# マイグレーション例
class MigrateCarSpecsToGrades < ActiveRecord::Migration[8.1]
  def up
    Car.find_each do |car|
      grade = car.grades.create!(
        name: "基本グレード",
        is_base_grade: true
      )

      # スペック値の移行
      SpecValue::SPEC_KEYS.each do |key|
        value = car.read_attribute(key)
        next if value.blank?

        grade.spec_values.create!(
          spec_key: key,
          spec_value: value.to_s
        )
      end
    end
  end

  def down
    # ロールバック処理
  end
end
```

### Step 1-5: 旧カラム削除マイグレーション
**ファイル**: `db/migrate/xxx_remove_spec_columns_from_cars.rb`

**注意**: このステップはStep 1-4の移行が正常完了し、確認後に実行

```ruby
class RemoveSpecColumnsFromCars < ActiveRecord::Migration[8.1]
  def change
    remove_column :cars, :frame_type, :string
    remove_column :cars, :engine_type, :string
    # ... 他のスペックカラムも同様
  end
end
```

### Step 1-6: GradesControllerの作成
**ファイル**: `app/controllers/grades_controller.rb`

**ルーティング**:
```ruby
# config/routes.rb
resources :cars do
  resources :grades, except: [:index]
end
```

**コントローラ内容**:
- `new` - 車にグレードを追加するフォーム
- `create` - グレード作成
- `show` - グレード詳細（スペック一覧）
- `edit` - グレード編集
- `update` - グレード更新
- `destroy` - グレード削除

### Step 1-7: グレード関連ビューの作成
**ファイル**:
- `app/views/grades/new.html.erb`
- `app/views/grades/show.html.erb`
- `app/views/grades/edit.html.erb`
- `app/views/grades/_form.html.erb`
- `app/views/grades/_spec_fields.html.erb`

### Step 1-8: 車詳細画面の更新
**ファイル**: `app/views/cars/show.html.erb`

**変更内容**:
- グレード一覧セクションの追加
- グレード追加ボタン
- 各グレードへのリンク

### Step 1-9: 車一覧・フォームの更新
**ファイル**:
- `app/views/cars/index.html.erb` - グレード数の表示
- `app/views/cars/_form.html.erb` - スペック入力部分の削除または調整

### Step 1-10: ロケールファイル更新
**ファイル**: `config/locales/ja.yml`

```yaml
ja:
  activerecord:
    models:
      grade: グレード
      spec_value: スペック値
    attributes:
      grade:
        name: グレード名
        model_code: 型式
        is_base_grade: 基本グレード
      spec_value:
        spec_key: 項目
        spec_value: 値
```

---

## Phase 2: デザインUI大幅変更

### 概要
ゲーム内で日記を読むようなUIに変更。情報密度を抑え、集中しやすい閲覧体験を実現。

### デザインコンセプト
- 背景に開かれた日記帳の一枚絵
- 情報以外を暗くして集中できるようにする
- 見開きで4つまでの情報を表示
- ページネーションで次のページへ

### Step 2-1: スタイルガイドの更新
**ファイル**: `docs/style-guide.md`

**追加・変更内容**:

```markdown
## 新デザインコンセプト：「ゲーム内日記帳」

### デザインキーワード
- **没入感** - ゲーム内UIのような集中できる体験
- **情報の焦点** - 読んでいる部分以外を暗くして注目させる
- **ページめくり** - 見開き4項目、ページネーションで移動

### 背景
- 開かれた日記帳の一枚絵を全画面背景に配置
- 推奨素材サイト:
  - Unsplash (https://unsplash.com) - "open book", "journal", "diary"で検索
  - Pexels (https://pexels.com)
  - Pixabay (https://pixabay.com)
- 画像サイズ: 1920x1080px以上推奨
- ファイル配置: `app/assets/images/background-diary.jpg`

### 一覧表示の変更
- 見開きレイアウト（左右2つずつ、計4項目）
- アクティブでない項目は半透明のオーバーレイ
- ページネーション: 5項目以上は次ページへ
```

### Step 2-2: 背景画像の準備
**ファイル**: `app/assets/images/background-diary.jpg`

**手順**:
1. フリー素材サイトから日記帳の画像をダウンロード
2. 必要に応じてリサイズ・色調整
3. `app/assets/images/`に配置

### Step 2-3: レイアウトファイルの更新
**ファイル**: `app/views/layouts/application.html.erb`

**変更内容**:
```erb
<body class="diary-layout">
  <div class="diary-background"></div>
  <div class="diary-content">
    <!-- 既存のヘッダー、メイン、フッター -->
  </div>
</body>
```

### Step 2-4: 新CSSの作成 - 背景と基本レイアウト
**ファイル**: `app/assets/stylesheets/diary-theme.css`

```css
/* 日記帳背景 */
.diary-background {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background-image: url('background-diary.jpg');
  background-size: cover;
  background-position: center;
  z-index: -1;
}

/* コンテンツエリア */
.diary-content {
  position: relative;
  z-index: 1;
  min-height: 100vh;
}

/* フォーカス効果（暗くなるオーバーレイ） */
.dimmed-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0, 0, 0, 0.5);
  z-index: 10;
  pointer-events: none;
}

/* フォーカス対象はオーバーレイより上 */
.focused-item {
  position: relative;
  z-index: 20;
}
```

### Step 2-5: 一覧画面の見開きレイアウト実装
**ファイル**: `app/assets/stylesheets/diary-theme.css` (追加)

```css
/* 見開きレイアウト */
.diary-spread {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: var(--space-xl);
  max-width: 900px;
  margin: 0 auto;
  padding: var(--space-2xl);
}

/* 見開きの左右ページ */
.diary-page-left,
.diary-page-right {
  display: flex;
  flex-direction: column;
  gap: var(--space-lg);
}

/* カード（見開きで最大4つ） */
.diary-card {
  background: var(--color-bg-cream);
  padding: var(--space-lg);
  border-radius: var(--radius-sm);
  box-shadow: 2px 2px 8px var(--color-shadow);
  transition: all 0.3s ease;
}

/* ホバー時のフォーカス効果 */
.diary-card:hover {
  transform: scale(1.02);
  box-shadow: 4px 4px 16px var(--color-shadow);
}
```

### Step 2-6: ページネーションの実装
**ファイル**: `app/controllers/cars_controller.rb`

**変更内容**:
```ruby
def index
  @cars = Car.recent.page(params[:page]).per(4)
end
```

**Gemfile追加**:
```ruby
gem 'kaminari'
```

### Step 2-7: ページネーションビューの作成
**ファイル**: `app/views/cars/index.html.erb`

```erb
<div class="diary-spread">
  <div class="diary-page-left">
    <% @cars.first(2).each do |car| %>
      <%= render 'car_diary_card', car: car %>
    <% end %>
  </div>
  <div class="diary-page-right">
    <% @cars.drop(2).each do |car| %>
      <%= render 'car_diary_card', car: car %>
    <% end %>
  </div>
</div>

<%= paginate @cars, theme: 'diary' %>
```

### Step 2-8: カスタムページネーションテーマ
**ファイル**: `app/views/kaminari/diary/_paginator.html.erb`

**デザイン**: 本のページめくり風のUI

### Step 2-9: JavaScript - フォーカス効果の実装
**ファイル**: `app/javascript/controllers/focus_controller.js`

**機能**:
- カードにホバーしたとき、他のカードを暗くする
- ホバーを外すと元に戻る

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["card", "overlay"]

  focus(event) {
    this.overlayTarget.classList.add("active")
    event.currentTarget.classList.add("focused-item")
  }

  unfocus(event) {
    this.overlayTarget.classList.remove("active")
    event.currentTarget.classList.remove("focused-item")
  }
}
```

### Step 2-10: 詳細画面の日記帳スタイル適用
**ファイル**: `app/views/cars/show.html.erb`, `app/views/grades/show.html.erb`

**変更内容**:
- 日記帳の1ページを見ているようなレイアウト
- 情報セクションごとに罫線区切り
- 手書き風の装飾要素

### Step 2-11: フォーム画面の日記帳スタイル適用
**ファイル**: `app/views/cars/_form.html.erb`, `app/views/grades/_form.html.erb`

**変更内容**:
- 日記に書き込むような入力体験
- 罫線背景のテキストエリア

### Step 2-12: レスポンシブ対応の更新
**ファイル**: `app/assets/stylesheets/diary-theme.css`

**変更内容**:
- モバイル: 1カードずつ表示
- タブレット: 見開き2カード
- デスクトップ: 見開き4カード

---

## Phase 3: タグ・コメント機能

### 概要
- スペック情報に信頼性タグを付与
- 各スペック項目に補足コメントを記入可能
- カーソルホバーで付箋風に表示

### タグの種類
| タグ名 | 説明 | 色 |
|--------|------|-----|
| 公式情報 | メーカー公式サイト等から | 深緑 |
| 非公式情報 | 個人ブログ等から | オレンジ |
| 記事情報 | ニュース記事等から（URL入力可） | 青 |
| 予測情報 | 推測に基づく | グレー |
| AI調べ | AIによる情報 | 紫 |

### Step 3-1: SpecTagモデルの作成
**ファイル**: `app/models/spec_tag.rb`, マイグレーション

```bash
bin/rails generate model SpecTag spec_value:references tag_type:string source_url:string
```

```ruby
# app/models/spec_tag.rb
class SpecTag < ApplicationRecord
  belongs_to :spec_value

  TAG_TYPES = %w[official unofficial article prediction ai_research].freeze
  TAG_LABELS = {
    'official' => '公式情報',
    'unofficial' => '非公式情報',
    'article' => '記事情報',
    'prediction' => '予測情報',
    'ai_research' => 'AI調べ'
  }.freeze

  validates :tag_type, presence: true, inclusion: { in: TAG_TYPES }

  def label
    TAG_LABELS[tag_type]
  end
end
```

### Step 3-2: SpecCommentモデルの作成
**ファイル**: `app/models/spec_comment.rb`, マイグレーション

```bash
bin/rails generate model SpecComment spec_value:references content:text
```

```ruby
# app/models/spec_comment.rb
class SpecComment < ApplicationRecord
  belongs_to :spec_value

  validates :content, presence: true
end
```

### Step 3-3: SpecValueモデルの関連付け更新
**ファイル**: `app/models/spec_value.rb`

```ruby
class SpecValue < ApplicationRecord
  belongs_to :grade
  has_many :spec_tags, dependent: :destroy
  has_many :spec_comments, dependent: :destroy

  accepts_nested_attributes_for :spec_tags, allow_destroy: true
  accepts_nested_attributes_for :spec_comments, allow_destroy: true

  def has_comments?
    spec_comments.any?
  end

  def has_tags?
    spec_tags.any?
  end
end
```

### Step 3-4: タグ・コメント用CSSの作成
**ファイル**: `app/assets/stylesheets/tags-comments.css`

```css
/* タグスタイル */
.spec-tag {
  display: inline-block;
  padding: 2px 8px;
  border-radius: 3px;
  font-size: 11px;
  font-weight: 500;
  margin-left: 8px;
}

.spec-tag--official { background: var(--color-accent-green); color: white; }
.spec-tag--unofficial { background: #E67E22; color: white; }
.spec-tag--article { background: var(--color-accent-blue); color: white; }
.spec-tag--prediction { background: #7A7067; color: white; }
.spec-tag--ai_research { background: #8E44AD; color: white; }

/* 付箋風コメント表示 */
.spec-comment-indicator {
  display: inline-block;
  width: 16px;
  height: 16px;
  background: #FFE066;
  border-radius: 2px;
  cursor: pointer;
  position: relative;
  margin-left: 8px;
}

.spec-comment-popup {
  position: absolute;
  top: 100%;
  left: 0;
  width: 200px;
  padding: 12px;
  background: #FFFACD;
  border: 1px solid #E6D85C;
  border-radius: 4px;
  box-shadow: 2px 2px 8px rgba(0,0,0,0.1);
  display: none;
  z-index: 100;
}

.spec-comment-indicator:hover .spec-comment-popup {
  display: block;
}
```

### Step 3-5: タグ選択UIの実装
**ファイル**: `app/views/grades/_spec_fields.html.erb` (部分)

```erb
<div class="spec-field" data-controller="spec-tag">
  <label><%= spec_label %></label>
  <div class="spec-input-group">
    <%= f.text_field spec_key %>

    <!-- タグ選択 -->
    <div class="tag-selector">
      <% SpecTag::TAG_TYPES.each do |tag_type| %>
        <%= f.check_box "tags[#{spec_key}][]", { value: tag_type }, tag_type, nil %>
        <%= f.label "tags[#{spec_key}][]", SpecTag::TAG_LABELS[tag_type], class: "tag-label tag-label--#{tag_type}" %>
      <% end %>
    </div>

    <!-- 記事URL入力（article選択時のみ表示） -->
    <div class="source-url-input" data-tag-target="urlField">
      <%= f.text_field "source_urls[#{spec_key}]", placeholder: "記事URL（任意）" %>
    </div>
  </div>
</div>
```

### Step 3-6: コメント入力UIの実装
**ファイル**: `app/views/grades/_spec_fields.html.erb` (追加)

```erb
<!-- コメント入力ボタン -->
<button type="button" class="add-comment-btn" data-action="click->spec-comment#toggle">
  📝 補足を追加
</button>

<div class="comment-input" data-spec-comment-target="input" style="display: none;">
  <%= f.text_area "comments[#{spec_key}]", rows: 2, placeholder: "補足情報やコメント..." %>
</div>
```

### Step 3-7: Stimulusコントローラの作成
**ファイル**: `app/javascript/controllers/spec_tag_controller.js`

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["urlField"]

  connect() {
    this.toggleUrlField()
  }

  toggleUrlField() {
    const articleChecked = this.element.querySelector('input[value="article"]')?.checked
    this.urlFieldTarget.style.display = articleChecked ? 'block' : 'none'
  }
}
```

### Step 3-8: GradesControllerの更新
**ファイル**: `app/controllers/grades_controller.rb`

```ruby
def grade_params
  params.require(:grade).permit(
    :name, :model_code,
    spec_values_attributes: [
      :id, :spec_key, :spec_value, :_destroy,
      spec_tags_attributes: [:id, :tag_type, :source_url, :_destroy],
      spec_comments_attributes: [:id, :content, :_destroy]
    ]
  )
end
```

### Step 3-9: 詳細画面でのタグ・コメント表示
**ファイル**: `app/views/grades/show.html.erb`

```erb
<% @grade.spec_values.each do |spec| %>
  <div class="spec-item">
    <dt><%= t("activerecord.attributes.spec_value.#{spec.spec_key}") %></dt>
    <dd>
      <%= spec.spec_value %>

      <!-- タグ表示 -->
      <% spec.spec_tags.each do |tag| %>
        <span class="spec-tag spec-tag--<%= tag.tag_type %>">
          <%= tag.label %>
          <% if tag.source_url.present? %>
            <a href="<%= tag.source_url %>" target="_blank">🔗</a>
          <% end %>
        </span>
      <% end %>

      <!-- コメント表示（付箋） -->
      <% if spec.has_comments? %>
        <span class="spec-comment-indicator">
          📝
          <div class="spec-comment-popup">
            <% spec.spec_comments.each do |comment| %>
              <p><%= comment.content %></p>
            <% end %>
          </div>
        </span>
      <% end %>
    </dd>
  </div>
<% end %>
```

### Step 3-10: ロケールファイル更新
**ファイル**: `config/locales/ja.yml`

```yaml
ja:
  activerecord:
    models:
      spec_tag: タグ
      spec_comment: コメント
    attributes:
      spec_tag:
        tag_type: タグ種別
        source_url: ソースURL
      spec_comment:
        content: コメント内容
  tags:
    official: 公式情報
    unofficial: 非公式情報
    article: 記事情報
    prediction: 予測情報
    ai_research: AI調べ
```

---

## Phase 4: 記事保存機能

### 概要
「気になる記事」として記事URLとコメントを掲示板形式で保存する機能。
**車との多対多関連**により、どの車に関する記事かを紐付け可能。

### ER図
```
┌─────────────────┐      ┌─────────────────┐      ┌─────────────────┐
│      cars       │      │  article_cars   │      │    articles     │
├─────────────────┤      ├─────────────────┤      ├─────────────────┤
│ id (PK)         │──┐   │ id (PK)         │   ┌──│ id (PK)         │
│ ...             │  └──<│ car_id (FK)     │   │  │ url             │
└─────────────────┘      │ article_id (FK) │>──┘  │ title           │
                         └─────────────────┘      │ comment         │
                                                  │ created_at      │
                                                  │ updated_at      │
                                                  └─────────────────┘
```

### Step 4-1: Articleモデルの作成
**ファイル**: `app/models/article.rb`, マイグレーション

```bash
bin/rails generate model Article url:string title:string comment:text
```

```ruby
# app/models/article.rb
class Article < ApplicationRecord
  has_many :article_cars, dependent: :destroy
  has_many :cars, through: :article_cars

  validates :url, presence: true
  validates :url, format: { with: URI::DEFAULT_PARSER.make_regexp, message: "は有効なURLを入力してください" }

  scope :recent, -> { order(created_at: :desc) }
  scope :for_car, ->(car_id) { joins(:article_cars).where(article_cars: { car_id: car_id }) }

  # URLからタイトルを自動取得（オプション）
  def fetch_title
    # 実装は Step 4-4 で
  end
end
```

### Step 4-1b: ArticleCarモデルの作成（中間テーブル）
**ファイル**: `app/models/article_car.rb`, マイグレーション

```bash
bin/rails generate model ArticleCar article:references car:references
```

```ruby
# app/models/article_car.rb
class ArticleCar < ApplicationRecord
  belongs_to :article
  belongs_to :car

  validates :article_id, uniqueness: { scope: :car_id }
end
```

### Step 4-1c: Carモデルの関連付け追加
**ファイル**: `app/models/car.rb`

```ruby
class Car < ApplicationRecord
  # 既存の関連付けに追加
  has_many :article_cars, dependent: :destroy
  has_many :articles, through: :article_cars
end
```

### Step 4-2: ArticlesControllerの作成
**ファイル**: `app/controllers/articles_controller.rb`

```ruby
class ArticlesController < ApplicationController
  def index
    @articles = Article.includes(:cars).recent.page(params[:page]).per(10)
    @new_article = Article.new
    @cars = Car.select(:id, :name, :maker).order(:name)  # 紐付け選択用

    # 車でフィルタリング（オプション）
    if params[:car_id].present?
      @articles = @articles.for_car(params[:car_id])
      @selected_car = Car.find(params[:car_id])
    end
  end

  def create
    @article = Article.new(article_params)
    if @article.save
      # 車との紐付け
      if params[:car_ids].present?
        params[:car_ids].each do |car_id|
          @article.article_cars.create(car_id: car_id)
        end
      end
      redirect_to articles_path, notice: '記事を保存しました'
    else
      @articles = Article.includes(:cars).recent.page(params[:page]).per(10)
      @cars = Car.select(:id, :name, :maker).order(:name)
      render :index
    end
  end

  def destroy
    @article = Article.find(params[:id])
    @article.destroy
    redirect_to articles_path, notice: '記事を削除しました'
  end

  private

  def article_params
    params.require(:article).permit(:url, :title, :comment)
  end
end
```

### Step 4-3: ルーティング追加
**ファイル**: `config/routes.rb`

```ruby
resources :articles, only: [:index, :create, :destroy]
```

### Step 4-4: URLからタイトル自動取得（オプション）
**ファイル**: `app/models/article.rb`, `Gemfile`

**Gemfile**:
```ruby
gem 'nokogiri'
gem 'open-uri'
```

```ruby
# app/models/article.rb
require 'open-uri'
require 'nokogiri'

def fetch_title
  return if url.blank?

  begin
    html = URI.open(url).read
    doc = Nokogiri::HTML(html)
    self.title = doc.at('title')&.text&.strip
  rescue => e
    Rails.logger.warn "Failed to fetch title: #{e.message}"
  end
end
```

### Step 4-5: 記事一覧ビューの作成
**ファイル**: `app/views/articles/index.html.erb`

```erb
<div class="container">
  <div class="page-header">
    <h1>📰 気になる記事</h1>
    <% if @selected_car %>
      <span class="filter-badge">
        <%= @selected_car.maker %> <%= @selected_car.name %> の記事
        <%= link_to "×", articles_path, class: "clear-filter" %>
      </span>
    <% end %>
  </div>

  <!-- 車でフィルタリング -->
  <div class="article-filter">
    <label>車で絞り込み:</label>
    <%= select_tag :car_filter,
        options_from_collection_for_select(@cars, :id, ->(c) { "#{c.maker} #{c.name}" }, params[:car_id]),
        include_blank: "すべての記事",
        onchange: "window.location.href = this.value ? '/articles?car_id=' + this.value : '/articles'" %>
  </div>

  <!-- 新規記事追加フォーム -->
  <div class="article-form-section">
    <%= form_with model: @new_article, class: "article-form" do |f| %>
      <div class="form-group">
        <%= f.text_field :url, placeholder: "記事のURLを貼り付け..." %>
      </div>
      <div class="form-group">
        <%= f.text_field :title, placeholder: "タイトル（空欄で自動取得）" %>
      </div>
      <div class="form-group">
        <%= f.text_area :comment, rows: 2, placeholder: "コメント（任意）" %>
      </div>

      <!-- 車との紐付け（複数選択可） -->
      <div class="form-group">
        <label>関連する車（任意・複数選択可）</label>
        <div class="car-checkboxes">
          <% @cars.each do |car| %>
            <%= check_box_tag "car_ids[]", car.id, false, id: "car_#{car.id}" %>
            <%= label_tag "car_#{car.id}", "#{car.maker} #{car.name}" %>
          <% end %>
        </div>
      </div>

      <%= f.submit "保存", class: "btn btn-primary" %>
    <% end %>
  </div>

  <!-- 記事一覧（掲示板風） -->
  <div class="article-board">
    <% @articles.each do |article| %>
      <div class="article-item">
        <div class="article-header">
          <a href="<%= article.url %>" target="_blank" class="article-link">
            <%= article.title.presence || article.url.truncate(50) %>
          </a>
          <span class="article-date"><%= l article.created_at, format: :short %></span>
        </div>

        <!-- 紐付けられた車を表示 -->
        <% if article.cars.any? %>
          <div class="article-cars">
            <% article.cars.each do |car| %>
              <%= link_to "#{car.maker} #{car.name}", car_path(car), class: "car-badge" %>
            <% end %>
          </div>
        <% end %>

        <% if article.comment.present? %>
          <div class="article-comment">
            <%= simple_format article.comment %>
          </div>
        <% end %>
        <div class="article-actions">
          <%= link_to "削除", article_path(article), method: :delete,
              data: { confirm: "この記事を削除しますか？" }, class: "btn btn-small btn-danger" %>
        </div>
      </div>
    <% end %>
  </div>

  <%= paginate @articles %>
</div>
```

### Step 4-6: 記事保存用CSS
**ファイル**: `app/assets/stylesheets/articles.css`

```css
/* 掲示板風スタイル */
.article-board {
  background: var(--color-bg-cream);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-sm);
  padding: var(--space-lg);
}

.article-item {
  padding: var(--space-md);
  border-bottom: 1px dashed var(--color-border);
  margin-bottom: var(--space-md);
}

.article-item:last-child {
  border-bottom: none;
  margin-bottom: 0;
}

.article-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: var(--space-sm);
}

.article-link {
  font-weight: 600;
  color: var(--color-accent-blue);
}

.article-date {
  font-size: 12px;
  color: var(--color-text-secondary);
}

.article-comment {
  background: var(--color-bg-paper);
  padding: var(--space-sm);
  border-left: 3px solid var(--color-border);
  font-size: 14px;
  margin-bottom: var(--space-sm);
}

/* 紐付け車バッジ */
.article-cars {
  display: flex;
  flex-wrap: wrap;
  gap: var(--space-xs);
  margin-bottom: var(--space-sm);
}

.car-badge {
  display: inline-block;
  padding: 2px 8px;
  background: var(--color-accent-green);
  color: white;
  font-size: 12px;
  border-radius: var(--radius-sm);
  text-decoration: none;
}

.car-badge:hover {
  background: var(--color-accent-green-hover);
  text-decoration: none;
}

/* フィルタリングUI */
.article-filter {
  margin-bottom: var(--space-lg);
  padding: var(--space-md);
  background: var(--color-bg-cream);
  border-radius: var(--radius-sm);
}

.filter-badge {
  display: inline-block;
  padding: var(--space-xs) var(--space-sm);
  background: var(--color-accent-blue);
  color: white;
  border-radius: var(--radius-sm);
  font-size: 13px;
  margin-left: var(--space-md);
}

.clear-filter {
  color: white;
  margin-left: var(--space-xs);
}

/* 車選択チェックボックス */
.car-checkboxes {
  display: flex;
  flex-wrap: wrap;
  gap: var(--space-sm);
}

.car-checkboxes label {
  display: inline-flex;
  align-items: center;
  gap: var(--space-xs);
  padding: var(--space-xs) var(--space-sm);
  background: var(--color-bg-paper);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-sm);
  cursor: pointer;
  font-size: 13px;
}

.car-checkboxes input[type="checkbox"]:checked + label,
.car-checkboxes label:has(input[type="checkbox"]:checked) {
  background: var(--color-accent-green);
  color: white;
  border-color: var(--color-accent-green);
}
```

### Step 4-7: ナビゲーションへのリンク追加
**ファイル**: `app/views/layouts/application.html.erb`

```erb
<nav class="site-nav">
  <%= link_to "マイコレクション", cars_path %>
  <%= link_to "気になる記事", articles_path %>
</nav>
```

---

## Phase 5: AI情報補足機能

### 概要
Claude APIを使用して、車名・メーカーからスペック情報を自動取得し、「AI調べ」タグを付与。

### 前提条件
- Anthropic APIキーの取得
- 環境変数での設定

### Step 5-1: Claude API用Gemの追加
**ファイル**: `Gemfile`

```ruby
gem 'anthropic'  # または faraday + 手動実装
```

### Step 5-2: API設定
**ファイル**: `config/initializers/anthropic.rb`

```ruby
Anthropic.configure do |config|
  config.api_key = ENV['ANTHROPIC_API_KEY']
end
```

**環境変数設定**:
```bash
# .env または credentials
ANTHROPIC_API_KEY=sk-ant-xxx...
```

### Step 5-3: CarSpecFetcherサービスの作成
**ファイル**: `app/services/car_spec_fetcher.rb`

```ruby
class CarSpecFetcher
  def initialize(car:, grade_name: nil, model_code: nil)
    @car = car
    @grade_name = grade_name || "最上位グレード"
    @model_code = model_code || "最新型"
  end

  def fetch
    prompt = build_prompt
    response = call_claude_api(prompt)
    parse_response(response)
  end

  private

  def build_prompt
    <<~PROMPT
      以下の車のスペック情報を調べてください。

      メーカー: #{@car.maker}
      車名: #{@car.name}
      年式: #{@car.year || '最新'}
      型式: #{@model_code}
      グレード: #{@grade_name}

      以下の項目について、わかる範囲でJSON形式で回答してください。
      わからない項目はnullとしてください。

      必要な項目:
      - engine_type (エンジン種別)
      - displacement (排気量)
      - horsepower (馬力)
      - torque_specs (トルク)
      - fuel_type (燃料種別)
      - fuel_efficiency (燃費)
      - length_mm (全長mm)
      - width_mm (全幅mm)
      - height_mm (全高mm)
      - wheelbase_mm (ホイールベースmm)
      - ground_clearance_mm (最低地上高mm)
      - drive_system (駆動方式)
      - suspension_type (サスペンション)
      - brake_type (ブレーキ)
      - tire_size (タイヤサイズ)

      注意:
      - 同じ車名で複数の世代がある場合は、指定された年式のものを回答
      - グレードが不明な場合は最上位グレードの情報を回答
      - 情報の混同を避けるため、回答する車種を明記してください

      回答形式:
      {
        "confirmed_car": "回答対象の車種（メーカー 車名 年式 グレード）",
        "specs": { ... }
      }
    PROMPT
  end

  def call_claude_api(prompt)
    client = Anthropic::Client.new
    response = client.messages.create(
      model: "claude-sonnet-4-20250514",
      max_tokens: 1024,
      messages: [{ role: "user", content: prompt }]
    )
    response.content.first.text
  end

  def parse_response(response)
    # JSON部分を抽出してパース
    json_match = response.match(/\{.*\}/m)
    return nil unless json_match

    JSON.parse(json_match[0])
  rescue JSON::ParserError => e
    Rails.logger.error "Failed to parse Claude response: #{e.message}"
    nil
  end
end
```

### Step 5-4: AI補足ボタンの実装
**ファイル**: `app/views/grades/edit.html.erb` または `new.html.erb`

```erb
<%= button_to "AIでスペックを補足",
    fetch_specs_car_grade_path(@car, @grade),
    method: :post,
    class: "btn btn-secondary",
    data: {
      confirm: "AIがスペック情報を調べます。既存の値は上書きされません。続行しますか？",
      turbo: false
    } %>
```

### Step 5-5: GradesControllerへのアクション追加
**ファイル**: `app/controllers/grades_controller.rb`

```ruby
def fetch_specs
  @grade = @car.grades.find(params[:id])
  fetcher = CarSpecFetcher.new(
    car: @car,
    grade_name: @grade.name,
    model_code: @grade.model_code
  )

  result = fetcher.fetch

  if result && result['specs']
    import_specs(result['specs'])
    redirect_to edit_car_grade_path(@car, @grade),
                notice: "#{result['confirmed_car']}のスペック情報を取得しました"
  else
    redirect_to edit_car_grade_path(@car, @grade),
                alert: "スペック情報の取得に失敗しました"
  end
end

private

def import_specs(specs)
  specs.each do |key, value|
    next if value.nil?
    next unless SpecValue::SPEC_KEYS.include?(key)

    spec_value = @grade.spec_values.find_or_initialize_by(spec_key: key)

    # 既存値がある場合はスキップ
    next if spec_value.persisted? && spec_value.spec_value.present?

    spec_value.spec_value = value.to_s
    spec_value.save!

    # AI調べタグを自動付与
    spec_value.spec_tags.create!(tag_type: 'ai_research')
  end
end
```

### Step 5-6: ルーティング追加
**ファイル**: `config/routes.rb`

```ruby
resources :cars do
  resources :grades do
    member do
      post :fetch_specs
    end
  end
end
```

### Step 5-7: エラーハンドリングとレート制限
**ファイル**: `app/services/car_spec_fetcher.rb` (追加)

```ruby
class CarSpecFetcher
  class RateLimitError < StandardError; end
  class ApiError < StandardError; end

  MAX_RETRIES = 3
  RETRY_DELAY = 2

  def call_claude_api(prompt)
    retries = 0
    begin
      # API呼び出し
    rescue Anthropic::RateLimitError => e
      retries += 1
      if retries <= MAX_RETRIES
        sleep RETRY_DELAY * retries
        retry
      end
      raise RateLimitError, "API rate limit exceeded"
    rescue => e
      raise ApiError, "API error: #{e.message}"
    end
  end
end
```

### Step 5-8: 新規グレード作成時のAI補足オプション
**ファイル**: `app/views/grades/new.html.erb`

```erb
<div class="form-group">
  <%= f.check_box :auto_fetch_specs, id: "auto_fetch_specs" %>
  <%= f.label :auto_fetch_specs, "AIでスペック情報を自動取得する" %>
  <small class="hint">保存後にAIがスペック情報を調べます</small>
</div>
```

---

## Phase 6: 地図ピンマップ機能

### 概要
Leaflet.jsを使用した世界地図上に、車が使用されている場所をピン留めする機能。

### ER図
```
┌─────────────────┐      ┌─────────────────┐      ┌─────────────────┐
│      cars       │      │  car_locations  │      │    locations    │
├─────────────────┤      ├─────────────────┤      ├─────────────────┤
│ id (PK)         │──┐   │ id (PK)         │   ┌──│ id (PK)         │
│ ...             │  └──<│ car_id (FK)     │   │  │ latitude        │
└─────────────────┘      │ location_id (FK)│>──┘  │ longitude       │
                         └─────────────────┘      │ title           │
                                                  │ description     │
                                                  │ source_url      │
                                                  │ created_at      │
                                                  │ updated_at      │
                                                  └─────────────────┘
                                                          │
                                                          │ has_many_attached
                                                          ▼
                                                  ┌─────────────────┐
                                                  │     images      │
                                                  │ (ActiveStorage) │
                                                  └─────────────────┘
```

### Step 6-1: Locationモデルの作成
**ファイル**: `app/models/location.rb`, マイグレーション

```bash
bin/rails generate model Location latitude:decimal longitude:decimal title:string description:text source_url:string
```

```ruby
# app/models/location.rb
class Location < ApplicationRecord
  has_many :car_locations, dependent: :destroy
  has_many :cars, through: :car_locations
  has_many_attached :images

  validates :latitude, presence: true, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }
  validates :title, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
```

### Step 6-2: CarLocationモデルの作成（中間テーブル）
**ファイル**: `app/models/car_location.rb`, マイグレーション

```bash
bin/rails generate model CarLocation car:references location:references
```

```ruby
# app/models/car_location.rb
class CarLocation < ApplicationRecord
  belongs_to :car
  belongs_to :location

  validates :car_id, uniqueness: { scope: :location_id }
end
```

### Step 6-3: Carモデルの関連付け更新
**ファイル**: `app/models/car.rb`

```ruby
class Car < ApplicationRecord
  has_many :car_locations, dependent: :destroy
  has_many :locations, through: :car_locations
  # ...
end
```

### Step 6-4: Leaflet.jsのセットアップ
**方法**: importmapまたはnpm

**importmapの場合** (`config/importmap.rb`):
```ruby
pin "leaflet", to: "https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"
```

**CSSの追加** (`app/views/layouts/application.html.erb`):
```erb
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
```

### Step 6-5: LocationsControllerの作成
**ファイル**: `app/controllers/locations_controller.rb`

```ruby
class LocationsController < ApplicationController
  def index
    @locations = Location.includes(:cars).all
    @cars = Car.select(:id, :name, :maker).order(:name)
    @selected_car_id = params[:car_id]

    if @selected_car_id.present?
      @filtered_locations = Location.joins(:car_locations)
                                    .where(car_locations: { car_id: @selected_car_id })
    else
      @filtered_locations = @locations
    end

    respond_to do |format|
      format.html
      format.json { render json: @filtered_locations.as_json(include: :cars) }
    end
  end

  def create
    @location = Location.new(location_params)

    if @location.save
      # 車との関連付け
      if params[:car_ids].present?
        params[:car_ids].each do |car_id|
          @location.car_locations.create(car_id: car_id)
        end
      end

      respond_to do |format|
        format.html { redirect_to locations_path, notice: 'ピンを追加しました' }
        format.json { render json: @location, status: :created }
      end
    else
      respond_to do |format|
        format.html { render :index }
        format.json { render json: @location.errors, status: :unprocessable_entity }
      end
    end
  end

  def show
    @location = Location.find(params[:id])
  end

  def destroy
    @location = Location.find(params[:id])
    @location.destroy
    redirect_to locations_path, notice: 'ピンを削除しました'
  end

  private

  def location_params
    params.require(:location).permit(:latitude, :longitude, :title, :description, :source_url, images: [])
  end
end
```

### Step 6-6: ルーティング追加
**ファイル**: `config/routes.rb`

```ruby
resources :locations, only: [:index, :create, :show, :destroy]
```

### Step 6-7: 地図ページのビュー作成
**ファイル**: `app/views/locations/index.html.erb`

```erb
<div class="container locations-page">
  <div class="page-header">
    <h1>🗺️ 使用場所マップ</h1>
  </div>

  <div class="map-layout">
    <!-- 左サイドバー：車一覧 -->
    <div class="car-sidebar">
      <h3>車を選択</h3>
      <ul class="car-filter-list">
        <li>
          <%= link_to "すべて表示", locations_path,
              class: @selected_car_id.blank? ? "active" : "" %>
        </li>
        <% @cars.each do |car| %>
          <li>
            <%= link_to "#{car.maker} #{car.name}", locations_path(car_id: car.id),
                class: @selected_car_id.to_s == car.id.to_s ? "active" : "",
                data: { car_id: car.id } %>
          </li>
        <% end %>
      </ul>
    </div>

    <!-- 地図エリア -->
    <div class="map-container"
         data-controller="map"
         data-map-locations-value="<%= @filtered_locations.to_json %>">
      <div id="map" style="height: 500px;"></div>
    </div>
  </div>

  <!-- ピン追加フォーム（モーダルまたは下部） -->
  <div class="location-form-section">
    <h3>新しいピンを追加</h3>
    <p class="hint">地図をクリックして位置を選択してください</p>

    <%= form_with model: Location.new, local: true, class: "location-form", data: { map_target: "form" } do |f| %>
      <%= f.hidden_field :latitude, data: { map_target: "latitude" } %>
      <%= f.hidden_field :longitude, data: { map_target: "longitude" } %>

      <div class="form-group">
        <%= f.label :title, "タイトル" %>
        <%= f.text_field :title, required: true, placeholder: "例: 〇〇での目撃情報" %>
      </div>

      <div class="form-group">
        <%= f.label :description, "説明" %>
        <%= f.text_area :description, rows: 3, placeholder: "詳細な情報..." %>
      </div>

      <div class="form-group">
        <%= f.label :source_url, "参考URL" %>
        <%= f.url_field :source_url, placeholder: "https://..." %>
      </div>

      <div class="form-group">
        <%= f.label :images, "画像" %>
        <%= f.file_field :images, multiple: true, accept: "image/*" %>
      </div>

      <div class="form-group">
        <label>関連する車（複数選択可）</label>
        <div class="car-checkboxes">
          <% @cars.each do |car| %>
            <%= check_box_tag "car_ids[]", car.id, false, id: "car_#{car.id}" %>
            <%= label_tag "car_#{car.id}", "#{car.maker} #{car.name}" %>
          <% end %>
        </div>
      </div>

      <%= f.submit "ピンを追加", class: "btn btn-primary" %>
    <% end %>
  </div>
</div>
```

### Step 6-8: Leaflet Stimulusコントローラの作成
**ファイル**: `app/javascript/controllers/map_controller.js`

```javascript
import { Controller } from "@hotwired/stimulus"
import L from "leaflet"

export default class extends Controller {
  static targets = ["form", "latitude", "longitude"]
  static values = { locations: Array }

  connect() {
    this.initMap()
    this.loadMarkers()
  }

  initMap() {
    // 世界地図の中心（東京あたり）
    this.map = L.map('map').setView([35.6762, 139.6503], 3)

    // タイルレイヤー（OpenStreetMap）
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors'
    }).addTo(this.map)

    // クリックでピン追加
    this.map.on('click', (e) => this.onMapClick(e))
  }

  loadMarkers() {
    this.locationsValue.forEach(location => {
      const marker = L.marker([location.latitude, location.longitude])
        .addTo(this.map)
        .bindPopup(this.createPopupContent(location))
    })
  }

  createPopupContent(location) {
    let content = `<strong>${location.title}</strong>`
    if (location.description) {
      content += `<p>${location.description}</p>`
    }
    if (location.cars && location.cars.length > 0) {
      content += `<p>車種: ${location.cars.map(c => c.name).join(', ')}</p>`
    }
    if (location.source_url) {
      content += `<a href="${location.source_url}" target="_blank">詳細を見る</a>`
    }
    return content
  }

  onMapClick(e) {
    const { lat, lng } = e.latlng

    // フォームに座標を設定
    if (this.hasLatitudeTarget) {
      this.latitudeTarget.value = lat.toFixed(6)
    }
    if (this.hasLongitudeTarget) {
      this.longitudeTarget.value = lng.toFixed(6)
    }

    // 一時マーカーを表示
    if (this.tempMarker) {
      this.map.removeLayer(this.tempMarker)
    }
    this.tempMarker = L.marker([lat, lng], {
      icon: L.divIcon({
        className: 'temp-marker',
        html: '📍'
      })
    }).addTo(this.map)
  }
}
```

### Step 6-9: 地図用CSSの作成
**ファイル**: `app/assets/stylesheets/locations.css`

```css
/* 地図レイアウト */
.map-layout {
  display: grid;
  grid-template-columns: 250px 1fr;
  gap: var(--space-lg);
}

/* サイドバー */
.car-sidebar {
  background: var(--color-bg-cream);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-sm);
  padding: var(--space-lg);
  max-height: 500px;
  overflow-y: auto;
}

.car-filter-list {
  list-style: none;
  padding: 0;
  margin: 0;
}

.car-filter-list li {
  margin-bottom: var(--space-sm);
}

.car-filter-list a {
  display: block;
  padding: var(--space-sm) var(--space-md);
  border-radius: var(--radius-sm);
  color: var(--color-text-primary);
  text-decoration: none;
}

.car-filter-list a:hover {
  background: var(--color-bg-old-paper);
}

.car-filter-list a.active {
  background: var(--color-accent-green);
  color: white;
}

/* 地図コンテナ */
.map-container {
  border: 1px solid var(--color-border);
  border-radius: var(--radius-sm);
  overflow: hidden;
}

/* 一時マーカー */
.temp-marker {
  font-size: 24px;
  animation: bounce 0.5s ease;
}

@keyframes bounce {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-10px); }
}

/* レスポンシブ */
@media (max-width: 768px) {
  .map-layout {
    grid-template-columns: 1fr;
  }

  .car-sidebar {
    max-height: 200px;
  }
}
```

### Step 6-10: ピン詳細ページの作成
**ファイル**: `app/views/locations/show.html.erb`

```erb
<div class="container">
  <div class="location-detail">
    <h1><%= @location.title %></h1>

    <div class="location-meta">
      <p>座標: <%= @location.latitude %>, <%= @location.longitude %></p>
      <p>登録日: <%= l @location.created_at, format: :long %></p>
    </div>

    <% if @location.description.present? %>
      <div class="location-description">
        <%= simple_format @location.description %>
      </div>
    <% end %>

    <% if @location.source_url.present? %>
      <p><a href="<%= @location.source_url %>" target="_blank">元記事を見る</a></p>
    <% end %>

    <% if @location.images.attached? %>
      <div class="location-images">
        <% @location.images.each do |image| %>
          <%= image_tag image, class: "location-image" %>
        <% end %>
      </div>
    <% end %>

    <div class="related-cars">
      <h3>関連する車</h3>
      <ul>
        <% @location.cars.each do |car| %>
          <li><%= link_to "#{car.maker} #{car.name}", car_path(car) %></li>
        <% end %>
      </ul>
    </div>

    <div class="location-actions">
      <%= link_to "戻る", locations_path, class: "btn" %>
      <%= link_to "削除", location_path(@location), method: :delete,
          data: { confirm: "このピンを削除しますか？" }, class: "btn btn-danger" %>
    </div>
  </div>
</div>
```

### Step 6-11: ナビゲーション更新
**ファイル**: `app/views/layouts/application.html.erb`

```erb
<nav class="site-nav">
  <%= link_to "マイコレクション", cars_path %>
  <%= link_to "気になる記事", articles_path %>
  <%= link_to "使用場所マップ", locations_path %>
</nav>
```

---

## 実装順序と依存関係

### 推奨実装順序
```
Phase 1 (グレード機能)
    ↓
Phase 2 (UI変更)
    ↓
Phase 3 (タグ・コメント) ←─ Phase 1に依存
    ↓
Phase 4 (記事保存) ←─ 独立して実装可能
    ↓
Phase 5 (AI補足) ←─ Phase 1, 3に依存
    ↓
Phase 6 (地図) ←─ 独立して実装可能
```

### 各フェーズの推定作業量

| Phase | 内容 | ステップ数 | 備考 |
|-------|------|-----------|------|
| 1 | グレード機能 | 10 | DB変更あり、慎重に |
| 2 | UI変更 | 12 | CSS中心、背景画像準備必要 |
| 3 | タグ・コメント | 10 | Phase 1完了後 |
| 4 | 記事保存 | 9 | 独立機能、車との紐付け含む |
| 5 | AI補足 | 8 | API設定必要 |
| 6 | 地図 | 11 | Leaflet導入 |

---

## 必要な外部リソース

### Gemの追加
```ruby
# Gemfile
gem 'kaminari'           # ページネーション (Phase 2)
gem 'anthropic'          # Claude API (Phase 5)
gem 'nokogiri'           # HTML解析 (Phase 4, オプション)
```

### 環境変数
```bash
# .env
ANTHROPIC_API_KEY=sk-ant-xxx...
```

### 外部サービス
| サービス | 用途 | 必須 |
|---------|------|------|
| Anthropic API | AI情報補足 | Phase 5で必須 |
| OpenStreetMap | 地図タイル | Phase 6で使用（無料） |

### 素材
| 素材 | 用途 | 調達方法 |
|------|------|---------|
| 日記帳背景画像 | UI背景 | Unsplash/Pexels/Pixabayから |

---

## 次のステップへの引き継ぎ情報

### 各フェーズ開始時の確認事項

**Phase 1開始時**:
- 現在のCarレコード数を確認
- データ移行のバックアップ計画
- テスト環境での動作確認

**Phase 2開始時**:
- 背景画像の準備状況
- Kaminari gemのインストール

**Phase 3開始時**:
- Phase 1の完了確認
- Gradeモデルの動作確認

**Phase 5開始時**:
- Anthropic APIキーの取得
- API利用料金の確認

**Phase 6開始時**:
- Leaflet.jsのインストール方法決定（importmap or npm）

---

## 変更履歴

| 日付 | 内容 |
|------|------|
| 2026-01-21 | 初版作成 |
| 2026-01-21 | Phase 4に車との多対多関連を追加（ArticleCarモデル） |

---

*このドキュメントはClaude Opusにより作成されました。実装はClaude SonnetまたはHaikuで続行可能です。*
