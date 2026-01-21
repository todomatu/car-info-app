class CreateSpecValues < ActiveRecord::Migration[8.1]
  def change
    create_table :spec_values do |t|
      t.references :grade, null: false, foreign_key: true
      t.string :spec_key
      t.text :spec_value

      t.timestamps
    end
  end
end
