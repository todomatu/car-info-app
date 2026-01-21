# Code Conventions & Style Guide

## General
- **Indentation**: 2 spaces
- **Encoding**: UTF-8
- **Language**: Japanese for UI (views, localization)

## Ruby/Rails Standards
- Follow Ruby style guide conventions
- Models contain business logic
- Controllers are thin (minimal logic)
- Be aware of N+1 queries

## Model Structure Pattern
```ruby
class ModelName < ApplicationRecord
  # 1. Associations
  has_many :relations, dependent: :destroy
  belongs_to :parent

  # 2. Validations
  validates :column, presence: true

  # 3. Constants
  CONSTANTS = %w[value1 value2].freeze

  # 4. Scopes
  scope :recent, -> { order(updated_at: :desc) }

  # 5. Methods
  def method_name
  end
end
```

## Controller Pattern
```ruby
class ExamplesController < ApplicationController
  before_action :set_example, only: %i[show edit update destroy]

  def index
    @examples = Example.recent
  end

  private

  def set_example
    @example = Example.find(params[:id])
  end

  def example_params
    params.require(:example).permit(:column1, :column2)
  end
end
```

## View Standards
- Use partials for reusable components (e.g., _form.html.erb)
- Use `t()` helper for localization
- CSS class naming: BEM style (e.g., .car-card, .car-card__header)

## Localization
File: `config/locales/ja.yml`
- Model names under `activerecord.models`
- Attribute names under `activerecord.attributes`
- Controller-specific messages under controller name

## Current Car Model Constants
- **BODY_TYPES**: セダン, SUV, ハッチバック, ワゴン, クーペ, ミニバン, 軽自動車, オープン, その他
- **DRIVE_SYSTEMS**: FF, FR, MR, RR, 4WD, AWD, その他
- **FUEL_TYPES**: ガソリン, 軽油, ハイブリッド, PHEV, EV, その他
- **SAFETY_FEATURES**: ABS, 横滑り防止装置, エアバッグ, 自動ブレーキ, 車線逸脱警報, バックカメラ, クルーズコントロール, デフロック

## Time Zone
- Asia/Tokyo

## Default Locale
- Japanese (:ja)
