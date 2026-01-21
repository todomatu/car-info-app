class AddDetailedSpecsToCars < ActiveRecord::Migration[8.1]
  def change
    add_column :cars, :displacement, :string
    add_column :cars, :horsepower, :string
    add_column :cars, :fuel_type, :string
    add_column :cars, :fuel_efficiency, :string
    add_column :cars, :length_mm, :integer
    add_column :cars, :width_mm, :integer
    add_column :cars, :height_mm, :integer
    add_column :cars, :wheelbase_mm, :integer
    add_column :cars, :ground_clearance_mm, :integer
    add_column :cars, :brake_type, :string
    add_column :cars, :tire_size, :string
    add_column :cars, :safety_features, :text
  end
end
