class SpecSearchService
  OLD_KEYWORDS = %w[旧 旧型 クラシック ビンテージ 前期 先代 初代 オールド].freeze

  attr_reader :result, :matched_car

  def initialize(car_name:, maker: nil)
    @car_name = car_name.to_s.strip
    @maker = maker.to_s.strip
    @has_old_keyword = detect_old_keyword
    @clean_name = clean_name
    @result = nil
    @matched_car = nil
  end

  # 最も一致度の高い1件を返す
  def find_best_match
    return nil if @clean_name.blank?

    candidates = if @has_old_keyword
                   search_with_old_priority
                 else
                   search_with_latest_priority
                 end

    @matched_car = candidates.first
    @result = @matched_car ? build_result(@matched_car) : nil
  end

  def found?
    @matched_car.present?
  end

  def not_found_message
    "「#{@car_name}」に該当する車種が見つかりませんでした"
  end

  def success_message
    return nil unless @matched_car
    "#{@matched_car.maker} #{@matched_car.name} (#{@matched_car.display_years}) のスペックを取得しました"
  end

  private

  def detect_old_keyword
    OLD_KEYWORDS.any? { |kw| @car_name.include?(kw) }
  end

  def clean_name
    result = @car_name.dup
    OLD_KEYWORDS.each { |kw| result.gsub!(kw, '') }
    result.strip
  end

  def search_with_latest_priority
    base_query = build_base_query

    # 現行モデルを優先
    current = base_query.current_models.newest_first.limit(1).to_a
    return current if current.any?

    # 現行がなければ生産終了モデル
    base_query.discontinued.newest_first.limit(1).to_a
  end

  def search_with_old_priority
    base_query = build_base_query

    # 旧車（10年以上前）を優先
    classic = base_query.classic.oldest_first.limit(1).to_a
    return classic if classic.any?

    # 旧車がなければ生産終了モデル
    discontinued = base_query.discontinued.oldest_first.limit(1).to_a
    return discontinued if discontinued.any?

    # どちらもなければ現行モデル（古い順）
    base_query.oldest_first.limit(1).to_a
  end

  def build_base_query
    query = CarSpecMaster.where("name LIKE ?", "%#{@clean_name}%")
    query = query.where("maker LIKE ?", "%#{@maker}%") if @maker.present?
    query
  end

  def build_result(master)
    specs = {}
    SpecValue::SPEC_KEYS.each do |key|
      value = master.send(key) if master.respond_to?(key)
      specs[key] = value.to_s if value.present?
    end
    {
      specs: specs,
      source: 'ai_research',  # AI調べタグ用
      matched_car: "#{master.maker} #{master.name} (#{master.display_years})"
    }
  end
end
