class RefactorPinmapStructure < ActiveRecord::Migration[8.1]
  def change
    # locationsからlocation_typeを削除
    remove_column :locations, :location_type, :string

    # car_locationsから不要カラムを削除
    remove_column :car_locations, :visited_date, :datetime
    remove_column :car_locations, :notes, :text

    # articlesにlocation_idを追加（nullable）
    add_reference :articles, :location, null: true, foreign_key: true
  end
end
