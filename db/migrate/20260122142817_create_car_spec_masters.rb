class CreateCarSpecMasters < ActiveRecord::Migration[8.1]
  def change
    create_table :car_spec_masters do |t|
      t.string :maker
      t.string :name
      t.string :body_type
      t.integer :model_year_start
      t.integer :model_year_end
      t.string :generation
      t.string :frame_type
      t.string :engine_type
      t.string :transmission_type
      t.string :suspension_type
      t.string :drive_system
      t.string :has_diff_lock
      t.string :displacement
      t.string :horsepower
      t.string :fuel_type
      t.string :fuel_efficiency
      t.string :torque_specs
      t.integer :length_mm
      t.integer :width_mm
      t.integer :height_mm
      t.integer :wheelbase_mm
      t.integer :ground_clearance_mm
      t.string :brake_type
      t.string :tire_size
      t.text :safety_features

      t.timestamps
    end

    add_index :car_spec_masters, :maker
    add_index :car_spec_masters, :name
    add_index :car_spec_masters, :model_year_start
    add_index :car_spec_masters, :model_year_end
    add_index :car_spec_masters, [:maker, :name]
  end
end
