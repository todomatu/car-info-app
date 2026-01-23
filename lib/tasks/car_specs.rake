namespace :car_specs do
  desc "Import car specs from CSV file"
  task :import, [:file_path] => :environment do |t, args|
    require 'csv'

    file_path = args[:file_path] || ENV['CSV_PATH']

    unless file_path && File.exist?(file_path)
      puts "Usage: bin/rails car_specs:import[/path/to/file.csv]"
      puts "Or: CSV_PATH=/path/to/file.csv bin/rails car_specs:import"
      exit 1
    end

    puts "Importing from: #{file_path}"

    count = 0
    errors = []

    CSV.foreach(file_path, headers: true, encoding: 'UTF-8') do |row|
      begin
        CarSpecMaster.find_or_initialize_by(
          maker: row['maker'],
          name: row['name'],
          model_year_start: row['model_year_start']
        ).tap do |spec|
          spec.assign_attributes(
            model_year_end: row['model_year_end'].presence,
            generation: row['generation'],
            body_type: row['body_type'],
            frame_type: row['frame_type'],
            engine_type: row['engine_type'],
            transmission_type: row['transmission_type'],
            suspension_type: row['suspension_type'],
            drive_system: row['drive_system'],
            has_diff_lock: row['has_diff_lock'],
            displacement: row['displacement'],
            horsepower: row['horsepower'],
            fuel_type: row['fuel_type'],
            fuel_efficiency: row['fuel_efficiency'],
            torque_specs: row['torque_specs'],
            length_mm: row['length_mm'],
            width_mm: row['width_mm'],
            height_mm: row['height_mm'],
            wheelbase_mm: row['wheelbase_mm'],
            ground_clearance_mm: row['ground_clearance_mm'],
            brake_type: row['brake_type'],
            tire_size: row['tire_size'],
            safety_features: row['safety_features']
          )
          spec.save!
          count += 1
        end
      rescue => e
        errors << "Row #{count + 1}: #{e.message}"
      end
    end

    puts "Imported: #{count} records"
    puts "Errors: #{errors.count}" if errors.any?
    errors.first(10).each { |e| puts "  - #{e}" }
  end

  desc "Export car specs to CSV file"
  task :export, [:file_path] => :environment do |t, args|
    require 'csv'

    file_path = args[:file_path] || "car_specs_export_#{Date.today}.csv"

    headers = %w[
      maker name body_type model_year_start model_year_end generation
      frame_type engine_type transmission_type suspension_type drive_system
      has_diff_lock displacement horsepower fuel_type fuel_efficiency torque_specs
      length_mm width_mm height_mm wheelbase_mm ground_clearance_mm
      brake_type tire_size safety_features
    ]

    CSV.open(file_path, 'w', encoding: 'UTF-8') do |csv|
      csv << headers
      CarSpecMaster.find_each do |spec|
        csv << headers.map { |h| spec.send(h) }
      end
    end

    puts "Exported to: #{file_path}"
    puts "Total records: #{CarSpecMaster.count}"
  end

  desc "Show stats about car spec master data"
  task stats: :environment do
    total = CarSpecMaster.count
    current = CarSpecMaster.current_models.count
    discontinued = CarSpecMaster.discontinued.count
    classic = CarSpecMaster.classic.count

    makers = CarSpecMaster.distinct.pluck(:maker).count

    puts "=== Car Spec Master Stats ==="
    puts "Total records: #{total}"
    puts "Current models: #{current}"
    puts "Discontinued: #{discontinued}"
    puts "Classic (10+ years): #{classic}"
    puts "Unique makers: #{makers}"
  end
end
