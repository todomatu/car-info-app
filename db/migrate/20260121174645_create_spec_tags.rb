class CreateSpecTags < ActiveRecord::Migration[8.1]
  def change
    create_table :spec_tags do |t|
      t.references :spec_value, null: false, foreign_key: true
      t.string :tag_type
      t.string :source_url

      t.timestamps
    end
  end
end
