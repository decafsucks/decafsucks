# frozen_string_literal: true

# The `geocoding` slice owns this table (see `slices/geocoding/relations/`).
ROM::SQL.migration do
  change do
    create_table :geocoding_cache_entries do
      primary_key :id
      # "search" or "reverse".
      column :lookup, :text, null: false
      # The normalized query, or the rounded point.
      column :key, :text, null: false
      column :results, :jsonb, null: false
      column :created_at, :timestamp, null: false, default: Sequel.lit("(now() at time zone 'utc')")

      index %i[lookup key], unique: true
    end
  end
end
