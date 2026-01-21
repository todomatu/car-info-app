class CreateCarLocations < ActiveRecord::Migration[8.1]
  def change
    create_table :car_locations do |t|
      t.references :car, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.datetime :visited_date
      t.text :notes

      t.timestamps
    end
  end
end
