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

ActiveRecord::Schema[8.0].define(version: 2025_05_14_132858) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "postgis"

  create_table "game_sessions", force: :cascade do |t|
    t.integer "board_size", null: false
    t.geometry "board_bounds", limit: {:srid=>0, :type=>"st_polygon"}, null: false
    t.string "active_turn", default: "walker"
    t.string "status", default: "pending"
    t.string "winner"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "ghosts", force: :cascade do |t|
    t.integer "trap_count", default: 0, null: false
    t.integer "haunt_count", default: 0, null: false
    t.bigint "game_session_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_session_id"], name: "index_ghosts_on_game_session_id"
  end

  create_table "traps", force: :cascade do |t|
    t.string "trap_type", null: false
    t.geometry "position", limit: {:srid=>0, :type=>"st_polygon"}, null: false
    t.bigint "game_session_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_session_id"], name: "index_traps_on_game_session_id"
  end

  create_table "walkers", force: :cascade do |t|
    t.geometry "position", limit: {:srid=>0, :type=>"st_polygon"}, null: false
    t.integer "step_count", default: 0, null: false
    t.integer "pray_count", default: 0, null: false
    t.integer "disarm_bomb_count", default: 0, null: false
    t.integer "faith_remaining", default: 2, null: false
    t.bigint "game_session_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_session_id"], name: "index_walkers_on_game_session_id"
  end

  add_foreign_key "ghosts", "game_sessions"
  add_foreign_key "traps", "game_sessions"
  add_foreign_key "walkers", "game_sessions"
end
