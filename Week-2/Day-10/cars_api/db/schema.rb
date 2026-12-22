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

ActiveRecord::Schema[8.1].define(version: 2026_12_22_072333) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "cars", force: :cascade do |t|
    t.bigint "dealer_id", null: false
    t.string "make", null: false
    t.integer "year", null: false
    t.integer "price_cents", default: 0, null: false
    t.string "vin"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "sold_at"
    t.index ["dealer_id"], name: "index_cars_on_dealer_id"
    t.index ["vin"], name: "index_cars_on_vin", unique: true
  end

  create_table "dealers", force: :cascade do |t|
    t.string "name", null: false
    t.string "city", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_dealers_on_name", unique: true
  end

  create_table "inspections", force: :cascade do |t|
    t.bigint "car_id", null: false
    t.date "inspected_on", null: false
    t.string "result", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["car_id"], name: "index_inspections_on_car_id"
  end

  add_foreign_key "cars", "dealers"
  add_foreign_key "inspections", "cars"
end
