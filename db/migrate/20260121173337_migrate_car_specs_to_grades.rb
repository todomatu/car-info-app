class MigrateCarSpecsToGrades < ActiveRecord::Migration[8.1]
  def up
    # Spec keys to migrate from cars table to spec_values
    spec_keys = %w[
      frame_type engine_type suspension_type drive_system has_diff_lock
      displacement horsepower fuel_type fuel_efficiency torque_specs
      length_mm width_mm height_mm wheelbase_mm ground_clearance_mm
      brake_type tire_size safety_features
    ]

    # For each car, create a base grade and migrate specs
    Car.find_each do |car|
      grade = car.grades.create!(
        name: "基本グレード",
        is_base_grade: true
      )

      # Migrate spec values
      spec_keys.each do |key|
        value = car.read_attribute(key)
        next if value.blank?

        grade.spec_values.create!(
          spec_key: key,
          spec_value: value.to_s
        )
      end
    end
  end

  def down
    Grade.delete_all
  end
end
