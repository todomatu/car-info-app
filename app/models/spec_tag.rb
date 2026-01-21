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
