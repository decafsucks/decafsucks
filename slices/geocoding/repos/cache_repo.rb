# frozen_string_literal: true

module Geocoding
  module Repos
    class CacheRepo < Geocoding::DB::Repo
      # Creates the entry for a lookup and key, or replaces the one that is there.
      #
      # It also deletes every entry older than `max_age`. A store follows a call to a geocoding
      # service, so this small extra query keeps the table from growing, with no scheduled task.
      #
      # @param results [Array<Hash>]
      # @param max_age [Integer] seconds
      # @return [void]
      def store(lookup:, key:, results:, max_age:)
        cache_entries.expired_after(max_age).delete
        cache_entries.command(:upsert).call(lookup:, key:, results: Sequel.pg_jsonb_wrap(results))
      end

      # Returns the entry for a lookup and key, or nil if there is none younger than `max_age`.
      #
      # @param max_age [Integer] seconds
      # @return [Geocoding::Structs::CacheEntry, nil]
      def find_fresh(lookup:, key:, max_age:)
        cache_entries.where(lookup:, key:).younger_than(max_age).one
      end
    end
  end
end
