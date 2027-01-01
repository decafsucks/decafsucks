# frozen_string_literal: true

ROM::SQL.migration do
  change do
    create_table :entries do
      primary_key :id
      foreign_key :user_id, :users, null: false
      foreign_key :cafe_id, :cafes, null: false
      column :visited_on, :date
      column :note, :text
      column :created_at, :timestamp, null: false, default: Sequel.lit("(now() at time zone 'utc')")

      # An entry needs a date or a note. With no note, `note` is NULL, never blank text.
      constraint :entries_date_or_note, Sequel.lit("visited_on IS NOT NULL OR note IS NOT NULL")
      constraint :entries_note_not_blank, Sequel.lit("note ~ '\\S'")
    end
  end
end
