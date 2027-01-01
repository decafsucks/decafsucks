# frozen_string_literal: true

module Geocoding
  module DB
    module Commands
      # Creates the cache entry for a lookup and key, or replaces the one that is there.
      class UpsertCacheEntry < ROM::SQL::Postgres::Commands::Upsert
        include Decafsucks::DB::Timestamps

        relation :cache_entries
        register_as :upsert
        result :one

        conflict_target %i[lookup key]
        update_statement(
          results: Sequel[:excluded][:results],
          created_at: NOW_UTC_SQL
        )
      end
    end
  end
end
