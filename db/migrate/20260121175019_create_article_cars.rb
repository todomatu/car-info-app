class CreateArticleCars < ActiveRecord::Migration[8.1]
  def change
    create_table :article_cars do |t|
      t.references :article, null: false, foreign_key: true
      t.references :car, null: false, foreign_key: true

      t.timestamps
    end
  end
end
