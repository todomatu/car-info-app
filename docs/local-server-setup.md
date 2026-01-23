# ローカルサーバー起動手順書

Car Info アプリをローカル環境で起動するための手順です。

## 前提条件

以下がインストールされている必要があります：

- **Ruby**: 3.4.7
- **Bundler**: `gem install bundler` でインストール
- **Git**: リポジトリのクローン用

### Rubyのインストール（未インストールの場合）

rbenvを使用する場合：
```bash
# rbenvのインストール（macOS）
brew install rbenv ruby-build

# rbenvの初期化（.bashrc または .zshrc に追加）
eval "$(rbenv init -)"

# Ruby 3.4.7 のインストール
rbenv install 3.4.7
rbenv global 3.4.7
```

---

## セットアップ手順

### 1. リポジトリのクローン（初回のみ）

```bash
git clone <リポジトリURL>
cd car-info-app
```

### 2. 依存関係のインストール

```bash
bundle install
```

### 3. データベースのセットアップ（初回のみ）

```bash
bin/rails db:prepare
```

または、データベースをリセットしたい場合：
```bash
bin/rails db:reset
```

### 4. サーバーの起動

以下のいずれかのコマンドでサーバーを起動します：

```bash
# 方法1: bin/dev を使用
bin/dev

# 方法2: rails server を直接使用
bin/rails server

# 方法3: 短縮形
bin/rails s
```

### 5. ブラウザでアクセス

サーバー起動後、ブラウザで以下のURLにアクセス：

```
http://localhost:3000
```

---

## 一括セットアップ（推奨）

初回セットアップ時は、以下のコマンドで依存関係のインストールからサーバー起動まで一括で行えます：

```bash
bin/setup
```

サーバーを起動せずにセットアップのみ行う場合：
```bash
bin/setup --skip-server
```

---

## ポート番号の変更

デフォルトのポート3000を変更したい場合：

```bash
bin/rails server -p 4000
```

---

## サーバーの停止

ターミナルで `Ctrl + C` を押してサーバーを停止します。

---

## トラブルシューティング

### `bundle install` でエラーが出る場合

```bash
# Bundlerの更新
gem update bundler

# 再度インストール
bundle install
```

### データベースエラーの場合

```bash
# データベースを再作成
bin/rails db:drop db:create db:migrate
```

### ポートが使用中の場合

```bash
# 使用中のプロセスを確認（macOS/Linux）
lsof -i :3000

# プロセスを終了
kill -9 <PID>
```

---

## 環境変数（必要な場合）

AI機能を使用する場合は、`ANTHROPIC_API_KEY` の設定が必要です：

```bash
export ANTHROPIC_API_KEY="your-api-key"
```

または、Rails credentials を使用：
```bash
bin/rails credentials:edit
```

---

## クイックリファレンス

| コマンド | 説明 |
|---------|------|
| `bin/setup` | 初回セットアップ（依存関係 + DB + サーバー起動） |
| `bin/rails s` | サーバー起動 |
| `bin/rails s -p 4000` | ポート4000でサーバー起動 |
| `bin/rails db:migrate` | マイグレーション実行 |
| `bin/rails c` | Railsコンソール起動 |
| `bin/rails routes` | ルーティング一覧表示 |
