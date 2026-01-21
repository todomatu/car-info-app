class CarSpecFetcher
  def initialize(car_name, reference_url = nil)
    @car_name = car_name
    @reference_url = reference_url
    @client = Anthropic::Client.new
  end

  def fetch_specs
    return { error: "API key not configured" } unless api_key_configured?

    prompt = build_prompt
    response = @client.messages(
      model: "claude-opus-4-5-20251101",
      max_tokens: 2048,
      messages: [
        { role: "user", content: prompt }
      ]
    )

    parse_response(response)
  rescue StandardError => e
    { error: "Failed to fetch specs: #{e.message}" }
  end

  private

  def api_key_configured?
    ENV["ANTHROPIC_API_KEY"].present?
  end

  def build_prompt
    prompt = "以下の車に関する技術仕様を日本語で詳しく提供してください:\n\n"
    prompt += "車名: #{@car_name}\n"
    prompt += "参考URL: #{@reference_url}\n" if @reference_url.present?

    prompt += <<~PROMPT

      以下のフォーマットで情報を提供してください。各項目が判明しない場合は、「不明」と記入してください。

      **基本情報**
      - ボディタイプ:
      - 年式:
      - メーカー:

      **エンジン・駆動系**
      - エンジン形式:
      - 排気量:
      - 馬力:
      - 使用燃料:
      - 燃費:
      - 駆動輪:
      - サスペンション形式:
      - ブレーキ形式:

      **寸法**
      - 全長 (mm):
      - 全幅 (mm):
      - 全高 (mm):
      - ホイールベース (mm):
      - 最低地上高 (mm):

      **タイヤ・その他**
      - 標準タイヤサイズ:
      - フレーム形式:
      - デフロック:
      - トルク特性:
      - 安全装備:

      各項目について、複数の情報がある場合はカンマで区切ってください。
    PROMPT

    prompt
  end

  def parse_response(response)
    content = response.dig("content", 0, "text") || ""

    specs = {
      raw_response: content,
      specs: parse_specs_from_text(content),
      source: "ai_research"
    }

    specs
  end

  def parse_specs_from_text(text)
    specs = {}
    current_section = nil

    text.lines.each do |line|
      # セクションヘッダーの検出
      if line.include?("**基本情報**")
        current_section = :basic
      elsif line.include?("**エンジン・駆動系**")
        current_section = :engine
      elsif line.include?("**寸法**")
        current_section = :dimensions
      elsif line.include?("**タイヤ・その他**")
        current_section = :other
      end

      # スペック行の解析（「- キー: 値」形式）
      if line.match?(/^- .+: .+$/)
        key, value = parse_spec_line(line)
        next if key.blank? || value.blank?

        spec_key = map_japanese_to_spec_key(key)
        specs[spec_key] = value if spec_key.present?
      end
    end

    specs
  end

  def parse_spec_line(line)
    # "- キー: 値" から "キー" と "値" を抽出
    match = line.match(/^- (.+?): (.+)$/)
    return [nil, nil] unless match

    [match[1].strip, match[2].strip]
  end

  def map_japanese_to_spec_key(japanese_key)
    mapping = {
      "ボディタイプ" => "body_type",
      "年式" => "year",
      "メーカー" => "maker",
      "エンジン形式" => "engine_type",
      "排気量" => "displacement",
      "馬力" => "horsepower",
      "使用燃料" => "fuel_type",
      "燃費" => "fuel_efficiency",
      "駆動輪" => "drive_system",
      "サスペンション形式" => "suspension_type",
      "ブレーキ形式" => "brake_type",
      "全長 (mm)" => "length_mm",
      "全幅 (mm)" => "width_mm",
      "全高 (mm)" => "height_mm",
      "ホイールベース (mm)" => "wheelbase_mm",
      "最低地上高 (mm)" => "ground_clearance_mm",
      "標準タイヤサイズ" => "tire_size",
      "フレーム形式" => "frame_type",
      "デフロック" => "has_diff_lock",
      "トルク特性" => "torque_specs",
      "安全装備" => "safety_features"
    }

    mapping[japanese_key]
  end
end
