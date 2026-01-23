# CarSpecMaster CSVインポートガイド

このドキュメントでは、CarSpecMasterテーブルにデータをインポートするためのCSVファイルの作成方法を説明します。

## 概要

CarSpecMasterは、車両のスペック検索用マスターデータを格納するテーブルです。CSVファイルからデータを一括インポートすることで、効率的にデータを登録できます。

## CSVファイルの配置場所

```
db/seeds/car_spec_masters.csv
```

**注意**: このファイルは`.gitignore`で除外されているため、gitにコミットされません。

## カラム一覧

| カラム名 | 型 | 必須 | 説明 | 例 |
|----------|------|------|------|-----|
| maker | 文字列 | **必須** | メーカー名 | Toyota, Honda, Suzuki |
| name | 文字列 | **必須** | 車名 | ランドクルーザー, ジムニー |
| body_type | 文字列 | | ボディタイプ | SUV, セダン, ワゴン |
| model_year_start | 整数 | **必須** | 販売開始年 | 2021 |
| model_year_end | 整数 | | 販売終了年（現行モデルは空欄） | 2024 |
| generation | 文字列 | | 世代 | 300系, JB64 |
| frame_type | 文字列 | | フレーム構造 | ラダーフレーム, モノコック |
| engine_type | 文字列 | | エンジン型式 | 1GR-FE, R06A |
| transmission_type | 文字列 | | トランスミッション | 6AT, 5MT, CVT |
| suspension_type | 文字列 | | サスペンション形式 | リジッドアクスル, 独立懸架 |
| drive_system | 文字列 | | 駆動方式 | 4WD, FR, FF |
| has_diff_lock | 文字列 | | デフロック有無 | あり, なし, オプション |
| displacement | 文字列 | | 排気量 | 3500cc, 660cc |
| horsepower | 文字列 | | 馬力 | 415ps, 64ps |
| fuel_type | 文字列 | | 燃料タイプ | ガソリン, ディーゼル, ハイブリッド |
| fuel_efficiency | 文字列 | | 燃費 | 8.0km/L, 16.6km/L |
| torque_specs | 文字列 | | トルク | 66.5kgf·m, 9.8kgf·m |
| length_mm | 整数 | | 全長(mm) | 4985 |
| width_mm | 整数 | | 全幅(mm) | 1980 |
| height_mm | 整数 | | 全高(mm) | 1925 |
| wheelbase_mm | 整数 | | ホイールベース(mm) | 2850 |
| ground_clearance_mm | 整数 | | 最低地上高(mm) | 225 |
| brake_type | 文字列 | | ブレーキ形式 | ベンチレーテッドディスク |
| tire_size | 文字列 | | タイヤサイズ | 265/55R20 |
| safety_features | テキスト | | 安全装備（複数可） | Toyota Safety Sense, 衝突被害軽減ブレーキ |

## CSVファイルのフォーマット

### 文字コード
- **UTF-8**（BOMなし推奨）

### 区切り文字
- カンマ（`,`）

### ヘッダー行
- 1行目は必ずカラム名のヘッダー行とする

### サンプルCSV

```csv
maker,name,body_type,model_year_start,model_year_end,generation,frame_type,engine_type,transmission_type,suspension_type,drive_system,has_diff_lock,displacement,horsepower,fuel_type,fuel_efficiency,torque_specs,length_mm,width_mm,height_mm,wheelbase_mm,ground_clearance_mm,brake_type,tire_size,safety_features
Toyota,ランドクルーザー300,SUV,2021,,300系,ラダーフレーム,V35A-FTS,10AT,ダブルウィッシュボーン/4リンク,4WD,あり,3500cc,415ps,ガソリン,8.0km/L,66.5kgf·m,4985,1980,1925,2850,225,ベンチレーテッドディスク,265/55R20,Toyota Safety Sense
Suzuki,ジムニー,SUV,2018,,JB64,ラダーフレーム,R06A,4AT/5MT,リジッドアクスル,4WD,なし,660cc,64ps,ガソリン,16.6km/L,9.8kgf·m,3395,1475,1725,2250,205,ディスク/ドラム,175/80R16,デュアルセンサーブレーキサポート
Toyota,ハイラックス,ピックアップ,2017,,GUN125,ラダーフレーム,2GD-FTV,6AT,ダブルウィッシュボーン/リーフリジッド,4WD,あり,2400cc,150ps,ディーゼル,11.7km/L,40.8kgf·m,5335,1855,1800,3085,286,ベンチレーテッドディスク,265/60R18,Toyota Safety Sense
```

## インポート方法

### 1. CSVファイルを配置

```bash
# db/seeds/car_spec_masters.csv にファイルを配置
cp your_data.csv db/seeds/car_spec_masters.csv
```

### 2. rakeタスクでインポート

```bash
# インポート実行
bin/rails car_spec_masters:import

# データを全削除してからインポート（リセット）
bin/rails car_spec_masters:import_reset
```

## テンプレートファイル

空のテンプレートファイルが以下にあります：

```
db/seeds/car_spec_masters_template.csv
```

このファイルをコピーして`car_spec_masters.csv`として保存し、データを入力してください。

## 注意事項

1. **必須項目**: `maker`, `name`, `model_year_start`は必須です。これらが空の行はスキップされます。

2. **現行モデル**: 現在も販売中のモデルは`model_year_end`を空欄にしてください。

3. **数値カラム**: `model_year_start`, `model_year_end`, `length_mm`等の数値カラムには数字のみを入力してください（単位は不要）。

4. **安全装備**: 複数の安全装備がある場合は、セル内で改行するか、カンマ区切りで記載してください。

5. **重複チェック**: インポート時、`maker` + `name` + `model_year_start` + `generation`の組み合わせが同一のレコードは更新されます。

## Excelでの編集時の注意

Excelで編集する場合は以下に注意してください：

1. **保存形式**: 「CSV UTF-8（コンマ区切り）」を選択
2. **数値の自動変換**: 年式などが日付に変換されないよう、セルを「文字列」形式に設定
3. **先頭のゼロ**: 必要に応じてセルを「文字列」形式に設定

## トラブルシューティング

### 文字化けする場合
- CSVファイルがUTF-8で保存されているか確認してください
- Excelで開いた場合は「データ」→「テキストから」で文字コードを指定してインポート

### インポートがスキップされる場合
- 必須項目（maker, name, model_year_start）が入力されているか確認してください
- ログファイル（`log/development.log`）でエラー内容を確認してください

### 数値が正しく入らない場合
- 数値カラムに単位（mm, ccなど）が含まれていないか確認してください
- 全角数字が使われていないか確認してください
