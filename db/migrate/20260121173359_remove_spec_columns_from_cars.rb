class RemoveSpecColumnsFromCars < ActiveRecord::Migration[8.1]
  def change
    remove_column :cars, :frame_type, :string
    remove_column :cars, :engine_type, :string
    remove_column :cars, :suspension_type, :string
    remove_column :cars, :drive_system, :string
    remove_column :cars, :has_diff_lock, :boolean
    remove_column :cars, :displacement, :string
    remove_column :cars, :horsepower, :string
    remove_column :cars, :fuel_type, :string
    remove_column :cars, :fuel_efficiency, :string
    remove_column :cars, :torque_specs, :text
    remove_column :cars, :length_mm, :integer
    remove_column :cars, :width_mm, :integer
    remove_column :cars, :height_mm, :integer
    remove_column :cars, :wheelbase_mm, :integer
    remove_column :cars, :ground_clearance_mm, :integer
    remove_column :cars, :brake_type, :string
    remove_column :cars, :tire_size, :string
    remove_column :cars, :safety_features, :text
  end
end
