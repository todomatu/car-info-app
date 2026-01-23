# Car Info - ゲーム内日記帳テーマガイド

## 新デザインコンセプト：「ゲーム内日記帳」

### 概要

ゲーム内で日記を読むようなUIに変更。情報密度を抑え、集中しやすい閲覧体験を実現します。

### デザインキーワード

- **没入感** - ゲーム内UIのような集中できる体験
- **情報の焦点** - 読んでいる部分以外を暗くして注目させる
- **ページめくり** - 見開き4項目、ページネーションで移動
- **手書き感** - 日記帳に書き込んでいる雰囲気

---

## 背景

### 日記帳背景画像

開かれた日記帳の一枚絵を全画面背景に配置します。

**推奨素材サイト:**
- [Unsplash](https://unsplash.com) - "open book", "journal", "diary", "notebook"で検索
- [Pexels](https://pexels.com)
- [Pixabay](https://pixabay.com)

**画像の要件:**
- サイズ: 1920x1080px以上推奨（高解像度対応の場合は2560x1440px以上）
- 形式: JPG（ファイルサイズ最適化）
- ファイル配置: `app/assets/images/background-diary.jpg`

**推奨画像の特徴:**
- 開かれたノートや日記帳の見開き
- 暖かみのある色調（セピア、ベージュ系）
- 文字を重ねても読みやすい控えめなテクスチャ
- 上下左右に余白があるレイアウト

### 背景のオーバーレイ

背景画像の上にセミトランスペアレントなオーバーレイを配置し、コンテンツの可読性を確保します。

```css
.diary-background::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: linear-gradient(
    rgba(255, 254, 245, 0.85),
    rgba(245, 240, 225, 0.85)
  );
  z-index: 1;
}
```

---

## レイアウト構造

### HTML構造

```html
<body class="diary-layout">
  <div class="diary-background"></div>
  <div class="diary-content">
    <header class="site-header">...</header>
    <main class="container">...</main>
    <footer class="site-footer">...</footer>
  </div>
</body>
```

### レイヤー構成

| レイヤー | z-index | 説明 |
|---------|---------|------|
| 背景画像 | -2 | 日記帳の背景 |
| オーバーレイ（背景用） | -1 | 可読性確保 |
| コンテンツ | 1 | ヘッダー、メイン、フッター |
| フォーカスオーバーレイ | 10 | ホバー時の暗くなるエフェクト |
| フォーカス対象 | 20 | ホバー中のカード |

---

## 一覧表示（見開きレイアウト）

### 概要

図鑑の見開きページをイメージ。左右に2枚ずつ、計4枚のカードを表示します。

### グリッド構成

```
┌──────────────────────────────────────────────────┐
│                                                  │
│  ┌────────────────┐    ┌────────────────┐       │
│  │                │    │                │       │
│  │    カード1     │    │    カード3     │       │
│  │   (左上)       │    │   (右上)       │       │
│  │                │    │                │       │
│  └────────────────┘    └────────────────┘       │
│                                                  │
│  ┌────────────────┐    ┌────────────────┐       │
│  │                │    │                │       │
│  │    カード2     │    │    カード4     │       │
│  │   (左下)       │    │   (右下)       │       │
│  │                │    │                │       │
│  └────────────────┘    └────────────────┘       │
│                                                  │
│           ◀ 前へ    2 / 5    次へ ▶            │
│                                                  │
└──────────────────────────────────────────────────┘
```

### CSSクラス構造

```css
.diary-spread {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: var(--space-xl);
  max-width: 1100px;
  margin: 0 auto;
}

.diary-page-left,
.diary-page-right {
  display: flex;
  flex-direction: column;
  gap: var(--space-lg);
}
```

---

## カードデザイン

### diary-card

図鑑の1ページ、またはノートの1枚をイメージ。

```
┌────────────────────────────────────┐
│  車名                    ★★★★☆   │
├────────────────────────────────────┤
│  メーカー: トヨタ  年式: 2024年    │
│  タイプ: セダン                    │
├────────────────────────────────────┤
│  気になった点をサッとメモ...       │
│  詳細な感想や所感...               │
├────────────────────────────────────┤
│  更新: 2024/01/15    [詳細] [編集] │
└────────────────────────────────────┘
```

### スタイル指針

- 背景: クリーム色（`var(--color-bg-cream)`）
- 枠線: ライトブラウン 1px solid
- 角丸: `var(--radius-sm)` (2px)
- 影: 軽い影で浮かせる（紙が重なっている感じ）
- ホバー時: スケール1.02、影を濃く

---

## フォーカス効果

### 概要

カードにホバーした際、他のカードを暗くして注目させるエフェクト。

### 動作

1. カードにマウスオーバー
2. 画面全体に半透明の暗いオーバーレイが表示
3. ホバー中のカードのみオーバーレイの上に表示
4. マウスアウトでオーバーレイが消える

### Stimulusコントローラ

```javascript
// app/javascript/controllers/focus_controller.js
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

### HTML使用例

```erb
<div class="diary-spread" data-controller="focus">
  <div class="diary-card"
       data-focus-target="card"
       data-action="mouseenter->focus#focus mouseleave->focus#unfocus">
    ...
  </div>
</div>
```

---

## ページネーション

### デザイン

本のページめくり風のシンプルなUI。

```
◀ 前へ    2 / 5    次へ ▶
```

### スタイル

- ナビゲーションボタン: 深緑（`var(--color-accent-green)`）
- ページ情報: クリーム背景、ボーダー付き
- ホバー時: ボタンがわずかに拡大

### Kaminariテンプレート

`app/views/kaminari/` 配下にカスタムテンプレートを配置。

---

## 詳細画面

### デザインコンセプト

日記帳の1ページを見開きで見ているイメージ。

### レイアウト

```
┌─────────────────────────────────────────────────┐
│  ページヘッダー（車名）                         │
├─────────────────────────────────────────────────┤
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ セクション: 基本情報                    │   │
│  │ ─────────────────────────────────────── │   │
│  │ 車名: プリウス                          │   │
│  │ メーカー: トヨタ                        │   │
│  │ 年式: 2024年                            │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ セクション: スペック情報                │   │
│  │ ─────────────────────────────────────── │   │
│  │ エンジン: 直列4気筒                     │   │
│  │ 排気量: 1800cc                          │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
└─────────────────────────────────────────────────┘
```

### スタイル指針

- 中央寄せ、最大幅制限
- セクションごとに見出しと区切り線
- 罫線区切りで情報を整理
- 手書き風の装飾要素（オプション）

---

## フォーム画面

### デザインコンセプト

日記に書き込むような入力体験。

### レイアウト

- フォームは1カラム中央配置
- 入力欄はノートの罫線風
- プレースホルダーは薄いグレー

### 入力欄スタイル

```css
.diary-input {
  background: var(--color-bg-paper);
  border: none;
  border-bottom: 1px solid var(--color-border);
  padding: var(--space-sm);
}

.diary-input:focus {
  border-bottom-color: var(--color-accent-green);
  outline: none;
}

.diary-textarea {
  background: repeating-linear-gradient(
    transparent,
    transparent 28px,
    var(--color-border) 28px,
    var(--color-border) 29px
  );
  line-height: 29px;
}
```

---

## レスポンシブ対応

### ブレークポイント

| 名前 | 幅 | カード表示 |
|------|-----|-----------|
| モバイル | ～599px | 1カード |
| タブレット | 600px～899px | 2カード（見開き） |
| デスクトップ | 900px～ | 4カード（見開き） |

### モバイル対応

```css
@media (max-width: 768px) {
  .diary-spread {
    grid-template-columns: 1fr;
  }
}
```

---

## ファイル構成

| ファイル | 説明 |
|---------|------|
| `app/assets/stylesheets/diary-theme.css` | 日記帳テーマのメインCSS |
| `app/assets/images/background-diary.jpg` | 背景画像 |
| `app/javascript/controllers/focus_controller.js` | フォーカス効果のコントローラ |
| `app/views/kaminari/` | カスタムページネーション |
| `app/views/layouts/application.html.erb` | diary-layoutクラス適用 |

---

## チェックリスト

- [ ] 背景画像の準備（`background-diary.jpg`）- ユーザーが素材サイトからダウンロード
- [x] diary-theme.css の作成
- [x] レイアウトファイルの更新（diary-layoutクラス追加）
- [x] 見開きレイアウトの実装
- [x] ページネーションの実装
- [x] フォーカス効果の実装
- [x] 詳細画面の日記帳スタイル適用
- [x] フォーム画面の日記帳スタイル適用
- [x] レスポンシブ対応
- [x] ナビゲーションの追加

---

*このドキュメントは Phase 2（デザインUI大幅変更）の実装ガイドです。*
