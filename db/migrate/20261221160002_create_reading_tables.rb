class CreateReadingTables < ActiveRecord::Migration[8.1]
  def change
    create_table :topics do |t|
      t.string :name_nl, null: false
      t.string :name_en, null: false
      t.string :emoji, null: false
      t.integer :position, default: 0, null: false
      t.boolean :active, default: true, null: false
      t.timestamps
    end

    create_table :sources do |t|
      t.string :kind, null: false, default: "wikipedia"
      t.string :host, null: false
      t.string :language, null: false
      t.boolean :active, default: true, null: false
      t.timestamps
    end

    create_table :references do |t|
      t.references :topic, null: false, foreign_key: true
      t.references :source, null: false, foreign_key: true
      t.references :counterpart, foreign_key: { to_table: :references }
      t.string :page_title, null: false
      t.string :import_status, null: false, default: "pending"
      t.text :import_error
      t.timestamps
    end

    create_table :passages do |t|
      t.references :reference, null: false, foreign_key: true
      t.integer :position, null: false
      t.string :title, null: false
      t.text :body, null: false
      t.string :source_url, null: false
      t.integer :level, null: false, default: 1
      t.string :status, null: false, default: "draft"
      t.timestamps
      t.index %i[reference_id position], unique: true
    end

    create_table :readings do |t|
      t.references :user, null: false, foreign_key: true
      t.references :passage, null: false, foreign_key: true
      t.datetime :completed_at, null: false
      t.datetime :archived_at
      t.timestamps
    end

    create_table :hidings do |t|
      t.references :user, null: false, foreign_key: true
      t.references :passage, null: false, foreign_key: true
      t.timestamps
      t.index %i[user_id passage_id], unique: true
    end
  end
end
