module CarsHelper
  # スペック入力フィールドのプレースホルダー
  def spec_placeholder(spec_key)
    placeholders = {
      'frame_type' => '例: モノコック、ラダーフレーム',
      'engine_type' => '例: 直列4気筒DOHC',
      'suspension_type' => '例: 前:マクファーソン 後:ダブルウィッシュボーン',
      'drive_system' => '駆動方式を選択',
      'has_diff_lock' => 'デフロックの有無',
      'displacement' => '例: 1998',
      'horsepower' => '例: 150',
      'fuel_type' => '燃料タイプを選択',
      'fuel_efficiency' => '例: 15.2km/L',
      'torque_specs' => '例: 20.4kgf・m/4,000rpm',
      'length_mm' => '例: 4535',
      'width_mm' => '例: 1775',
      'height_mm' => '例: 1460',
      'wheelbase_mm' => '例: 2700',
      'ground_clearance_mm' => '例: 145',
      'brake_type' => '例: 前:ベンチレーテッドディスク 後:ディスク',
      'tire_size' => '例: 215/55R17',
      'safety_features' => '例: ABS, エアバッグ, 自動ブレーキ'
    }
    placeholders[spec_key] || ''
  end
end
