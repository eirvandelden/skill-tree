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

ActiveRecord::Schema[8.1].define(version: 2026_12_21_160002) do
  create_table "appkit_push_subscriptions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "endpoint", null: false
    t.string "p256dh_key"
    t.string "auth_key"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["endpoint"], name: "index_appkit_push_subscriptions_on_endpoint", unique: true
    t.index ["user_id"], name: "index_appkit_push_subscriptions_on_user_id"
  end

  create_table "hidings", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "passage_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["passage_id"], name: "index_hidings_on_passage_id"
    t.index ["user_id", "passage_id"], name: "index_hidings_on_user_id_and_passage_id", unique: true
    t.index ["user_id"], name: "index_hidings_on_user_id"
  end

  create_table "passages", force: :cascade do |t|
    t.integer "reference_id", null: false
    t.integer "position", null: false
    t.string "title", null: false
    t.text "body", null: false
    t.string "source_url", null: false
    t.integer "level", default: 1, null: false
    t.string "status", default: "draft", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reference_id", "position"], name: "index_passages_on_reference_id_and_position", unique: true
    t.index ["reference_id"], name: "index_passages_on_reference_id"
  end

  create_table "readings", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "passage_id", null: false
    t.datetime "completed_at", null: false
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["passage_id"], name: "index_readings_on_passage_id"
    t.index ["user_id"], name: "index_readings_on_user_id"
  end

  create_table "references", force: :cascade do |t|
    t.integer "topic_id", null: false
    t.integer "source_id", null: false
    t.integer "counterpart_id"
    t.string "page_title", null: false
    t.string "import_status", default: "pending", null: false
    t.text "import_error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["counterpart_id"], name: "index_references_on_counterpart_id"
    t.index ["source_id"], name: "index_references_on_source_id"
    t.index ["topic_id"], name: "index_references_on_topic_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "token", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "last_active_at"
    t.index ["token"], name: "index_sessions_on_token", unique: true
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "sources", force: :cascade do |t|
    t.string "kind", default: "wikipedia", null: false
    t.string "host", null: false
    t.string "language", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "topics", force: :cascade do |t|
    t.string "name_nl", null: false
    t.string "name_en", null: false
    t.string "emoji", null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.boolean "active", default: true, null: false
    t.integer "role", default: 0, null: false
    t.string "locale", default: "en", null: false
    t.string "timezone", default: "UTC", null: false
    t.integer "color_scheme", default: 0, null: false
    t.integer "light_theme", default: 1, null: false
    t.integer "dark_theme", default: 1, null: false
    t.string "name"
    t.datetime "last_login_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "level", default: 1, null: false
    t.string "reading_language", default: "nl", null: false
    t.boolean "dyslexia_font", default: false, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "appkit_push_subscriptions", "users"
  add_foreign_key "hidings", "passages"
  add_foreign_key "hidings", "users"
  add_foreign_key "passages", "references"
  add_foreign_key "readings", "passages"
  add_foreign_key "readings", "users"
  add_foreign_key "references", "references", column: "counterpart_id"
  add_foreign_key "references", "sources"
  add_foreign_key "references", "topics"
  add_foreign_key "sessions", "users"
end
