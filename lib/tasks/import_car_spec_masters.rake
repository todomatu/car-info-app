require "csv"

namespace :car_spec_masters do
  desc "Import CarSpecMaster data from CSV"
  task import: :environment do
    csv_path = Rails.root.join("db/seeds/car_spec_masters.csv")

    unless File.exist?(csv_path)
      puts "Error: CSV file not found at #{csv_path}"
      puts "Please create the file or copy from db/seeds/car_spec_masters_template.csv"
      exit 1
    end

    import_from_csv(csv_path)
  end

  desc "Reset and import CarSpecMaster data from CSV"
  task import_reset: :environment do
    csv_path = Rails.root.join("db/seeds/car_spec_masters.csv")

    unless File.exist?(csv_path)
      puts "Error: CSV file not found at #{csv_path}"
      puts "Please create the file or copy from db/seeds/car_spec_masters_template.csv"
      exit 1
    end

    puts "Deleting all existing CarSpecMaster records..."
    CarSpecMaster.delete_all
    puts "Deleted."

    import_from_csv(csv_path)
  end

  private

  def import_from_csv(csv_path)
    puts "Importing from #{csv_path}..."

    imported = 0
    updated = 0
    skipped = 0

    CSV.foreach(csv_path, headers: true, encoding: "UTF-8") do |row|
      # 必須項目チェック
      if row["maker"].blank? || row["name"].blank? || row["model_year_start"].blank?
        skipped += 1
        puts "Skipped row: missing required fields (maker, name, or model_year_start)"
        next
      end

      # 既存レコードを検索（maker + name + model_year_start + generation で一意）
      existing = CarSpecMaster.find_by(
        maker: row["maker"],
        name: row["name"],
        model_year_start: row["model_year_start"].to_i,
        generation: row["generation"]
      )

      attributes = {
        maker: row["maker"],
        name: row["name"],
        body_type: row["body_type"],
        model_year_start: row["model_year_start"].to_i,
        model_year_end: row["model_year_end"].presence&.to_i,
        generation: row["generation"],
        frame_type: row["frame_type"],
        engine_type: row["engine_type"],
        transmission_type: row["transmission_type"],
        suspension_type: row["suspension_type"],
        drive_system: row["drive_system"],
        has_diff_lock: row["has_diff_lock"],
        displacement: row["displacement"],
        horsepower: row["horsepower"],
        fuel_type: row["fuel_type"],
        fuel_efficiency: row["fuel_efficiency"],
        torque_specs: row["torque_specs"],
        length_mm: row["length_mm"].presence&.to_i,
        width_mm: row["width_mm"].presence&.to_i,
        height_mm: row["height_mm"].presence&.to_i,
        wheelbase_mm: row["wheelbase_mm"].presence&.to_i,
        ground_clearance_mm: row["ground_clearance_mm"].presence&.to_i,
        brake_type: row["brake_type"],
        tire_size: row["tire_size"],
        safety_features: row["safety_features"]
      }

      if existing
        existing.update!(attributes)
        updated += 1
        puts "Updated: #{row['maker']} #{row['name']} (#{row['model_year_start']})"
      else
        CarSpecMaster.create!(attributes)
        imported += 1
        puts "Imported: #{row['maker']} #{row['name']} (#{row['model_year_start']})"
      end
    rescue StandardError => e
      skipped += 1
      puts "Error importing row: #{e.message}"
    end

    puts ""
    puts "Import completed!"
    puts "  Imported: #{imported}"
    puts "  Updated:  #{updated}"
    puts "  Skipped:  #{skipped}"
    puts "  Total:    #{CarSpecMaster.count}"
  end
end
