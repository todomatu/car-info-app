# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_01_22_205337) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "article_cars", force: :cascade do |t|
    t.integer "article_id", null: false
    t.integer "car_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["article_id"], name: "index_article_cars_on_article_id"
    t.index ["car_id"], name: "index_article_cars_on_car_id"
  end

  create_table "articles", force: :cascade do |t|
    t.text "comment"
    t.datetime "created_at", null: false
    t.integer "location_id"
    t.string "title"
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["location_id"], name: "index_articles_on_location_id"
  end

  create_table "car_locations", force: :cascade do |t|
    t.integer "car_id", null: false
    t.datetime "created_at", null: false
    t.integer "location_id", null: false
    t.datetime "updated_at", null: false
    t.index ["car_id"], name: "index_car_locations_on_car_id"
    t.index ["location_id"], name: "index_car_locations_on_location_id"
  end

  create_table "car_spec_masters", force: :cascade do |t|
    t.string "body_type"
    t.string "brake_type"
    t.datetime "created_at", null: false
    t.string "displacement"
    t.string "drive_system"
    t.string "engine_type"
    t.string "frame_type"
    t.string "fuel_efficiency"
    t.string "fuel_type"
    t.string "generation"
    t.integer "ground_clearance_mm"
    t.string "has_diff_lock"
    t.integer "height_mm"
    t.string "horsepower"
    t.integer "length_mm"
    t.string "maker"
    t.integer "model_year_end"
    t.integer "model_year_start"
    t.string "name"
    t.text "safety_features"
    t.string "suspension_type"
    t.string "tire_size"
    t.string "torque_specs"
    t.string "transmission_type"
    t.datetime "updated_at", null: false
    t.integer "wheelbase_mm"
    t.integer "width_mm"
    t.index ["maker", "name"], name: "index_car_spec_masters_on_maker_and_name"
    t.index ["maker"], name: "index_car_spec_masters_on_maker"
    t.index ["model_year_end"], name: "index_car_spec_masters_on_model_year_end"
    t.index ["model_year_start"], name: "index_car_spec_masters_on_model_year_start"
    t.index ["name"], name: "index_car_spec_masters_on_name"
  end

  create_table "cars", force: :cascade do |t|
    t.string "body_type"
    t.datetime "created_at", null: false
    t.text "detailed_note"
    t.string "maker"
    t.string "name"
    t.text "quick_note"
    t.integer "rating"
    t.string "reference_url"
    t.datetime "updated_at", null: false
    t.integer "year"
  end

  create_table "grades", force: :cascade do |t|
    t.integer "car_id", null: false
    t.datetime "created_at", null: false
    t.boolean "is_base_grade"
    t.string "model_code"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["car_id"], name: "index_grades_on_car_id"
  end

  create_table "locations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.decimal "latitude"
    t.decimal "longitude"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "spec_comments", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "spec_value_id", null: false
    t.datetime "updated_at", null: false
    t.index ["spec_value_id"], name: "index_spec_comments_on_spec_value_id"
  end

  create_table "spec_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "source_url"
    t.integer "spec_value_id", null: false
    t.string "tag_type"
    t.datetime "updated_at", null: false
    t.index ["spec_value_id"], name: "index_spec_tags_on_spec_value_id"
  end

  create_table "spec_values", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "grade_id", null: false
    t.string "spec_key"
    t.text "spec_value"
    t.datetime "updated_at", null: false
    t.index ["grade_id"], name: "index_spec_values_on_grade_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "article_cars", "articles"
  add_foreign_key "article_cars", "cars"
  add_foreign_key "articles", "locations"
  add_foreign_key "car_locations", "cars"
  add_foreign_key "car_locations", "locations"
  add_foreign_key "grades", "cars"
  add_foreign_key "spec_comments", "spec_values"
  add_foreign_key "spec_tags", "spec_values"
  add_foreign_key "spec_values", "grades"
end
