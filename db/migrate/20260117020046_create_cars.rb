class CreateCars < ActiveRecord::Migration[8.1]
  def change
    create_table :cars do |t|
      t.string :name
      t.string :maker
      t.integer :year
      t.string :body_type
      t.text :quick_note
      t.text :detailed_note
      t.string :reference_url
      t.integer :rating

      t.timestamps
    end
  end
end
