class CreateGrades < ActiveRecord::Migration[8.1]
  def change
    create_table :grades do |t|
      t.references :car, null: false, foreign_key: true
      t.string :name
      t.string :model_code
      t.boolean :is_base_grade

      t.timestamps
    end
  end
end
