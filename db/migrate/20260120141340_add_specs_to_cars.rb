class AddSpecsToCars < ActiveRecord::Migration[8.1]
  def change
    add_column :cars, :frame_type, :string
    add_column :cars, :engine_type, :string
    add_column :cars, :suspension_type, :string
    add_column :cars, :drive_system, :string
    add_column :cars, :has_diff_lock, :boolean
    add_column :cars, :torque_specs, :text
  end
end
