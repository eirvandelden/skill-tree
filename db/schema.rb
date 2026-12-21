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

  create_table "faultline_error_contexts", force: :cascade do |t|
    t.integer "error_occurrence_id", null: false
    t.string "key", null: false
    t.text "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["error_occurrence_id", "key"], name: "index_faultline_error_contexts_on_error_occurrence_id_and_key"
    t.index ["error_occurrence_id"], name: "index_faultline_error_contexts_on_error_occurrence_id"
  end

  create_table "faultline_error_groups", force: :cascade do |t|
    t.string "fingerprint", null: false
    t.string "exception_class", null: false
    t.text "sanitized_message", null: false
    t.string "file_path"
    t.integer "line_number"
    t.string "method_name"
    t.integer "occurrences_count", default: 0
    t.datetime "first_seen_at"
    t.datetime "last_seen_at"
    t.string "status", default: "unresolved"
    t.datetime "resolved_at"
    t.datetime "last_notified_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exception_class"], name: "index_faultline_error_groups_on_exception_class"
    t.index ["fingerprint"], name: "index_faultline_error_groups_on_fingerprint", unique: true
    t.index ["last_seen_at"], name: "index_faultline_error_groups_on_last_seen_at"
    t.index ["status"], name: "index_faultline_error_groups_on_status"
  end

  create_table "faultline_error_occurrences", force: :cascade do |t|
    t.integer "error_group_id", null: false
    t.string "exception_class", null: false
    t.text "message", null: false
    t.text "backtrace"
    t.string "request_method"
    t.string "request_url"
    t.text "request_params"
    t.text "request_headers"
    t.string "user_agent"
    t.string "ip_address"
    t.bigint "user_id"
    t.string "user_type"
    t.string "session_id"
    t.string "environment"
    t.string "hostname"
    t.string "process_id"
    t.json "local_variables"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_faultline_error_occurrences_on_created_at"
    t.index ["error_group_id", "created_at"], name: "idx_on_error_group_id_created_at_98b32c40ac"
    t.index ["error_group_id"], name: "index_faultline_error_occurrences_on_error_group_id"
    t.index ["user_type", "user_id"], name: "index_faultline_error_occurrences_on_user_type_and_user_id"
  end

  create_table "faultline_request_profiles", force: :cascade do |t|
    t.integer "request_trace_id", null: false
    t.text "profile_data", null: false
    t.string "mode", default: "cpu"
    t.integer "samples", default: 0
    t.float "interval_ms"
    t.datetime "created_at", null: false
    t.index ["request_trace_id"], name: "index_faultline_request_profiles_on_request_trace_id"
  end

  create_table "faultline_request_traces", force: :cascade do |t|
    t.string "endpoint", null: false
    t.string "http_method", null: false
    t.string "path"
    t.integer "status"
    t.float "duration_ms"
    t.float "db_runtime_ms"
    t.float "view_runtime_ms"
    t.integer "db_query_count", default: 0
    t.datetime "created_at", null: false
    t.json "spans"
    t.boolean "has_profile", default: false
    t.index ["created_at"], name: "index_faultline_request_traces_on_created_at"
    t.index ["endpoint", "created_at"], name: "index_faultline_request_traces_on_endpoint_and_created_at"
    t.index ["endpoint"], name: "index_faultline_request_traces_on_endpoint"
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
  add_foreign_key "faultline_error_contexts", "faultline_error_occurrences", column: "error_occurrence_id"
  add_foreign_key "faultline_error_occurrences", "faultline_error_groups", column: "error_group_id"
  add_foreign_key "faultline_request_profiles", "faultline_request_traces", column: "request_trace_id", on_delete: :cascade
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
