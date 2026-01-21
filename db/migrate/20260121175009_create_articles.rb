class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.string :url
      t.string :title
      t.text :comment

      t.timestamps
    end
  end
end
