# frozen_string_literal: true

ROM::SQL.migration do
  up do
    create_table :cafes do
      primary_key :id
      column :name, :text, null: false
      column :name_dmetaphone, :text, null: false
      column :address, :text, null: false
      column :lat, :decimal, null: false
      column :lng, :decimal, null: false
      column :created_at, :timestamp, null: false, default: Sequel.lit("(now() at time zone 'utc')")
      column :closed_at, :timestamp
    end

    run <<~SQL
      CREATE UNIQUE INDEX cafes_name_dmetaphone_lat_lng_unique
      ON cafes (name_dmetaphone, round(lat, 4), round(lng, 4))
      WHERE closed_at IS NULL
    SQL
  end

  down do
    drop_table :cafes
  end
end
