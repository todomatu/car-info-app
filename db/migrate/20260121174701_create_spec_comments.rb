class CreateSpecComments < ActiveRecord::Migration[8.1]
  def change
    create_table :spec_comments do |t|
      t.references :spec_value, null: false, foreign_key: true
      t.text :content

      t.timestamps
    end
  end
end
