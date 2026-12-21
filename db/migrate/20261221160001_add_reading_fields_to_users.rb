class AddReadingFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :level, :integer, default: 1, null: false
    add_column :users, :reading_language, :string, default: "nl", null: false
    add_column :users, :dyslexia_font, :boolean, default: false, null: false
  end
end
