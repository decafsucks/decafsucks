# frozen_string_literal: true

module Geocoding
  module Relations
    # Cached answers from the geocoding services.
    #
    # Only this slice uses the table, so the relation is here and not in `app/relations/`.
    class CacheEntries < Geocoding::DB::Relation
      schema :geocoding_cache_entries, as: :cache_entries, infer: true

      # The time that is a number of seconds before now, by the database clock, so that it matches
      # the UTC default on `created_at`.
      AGE_LIMIT_SQL = "(now() at time zone 'utc') - make_interval(secs => ?)"
      private_constant :AGE_LIMIT_SQL

      # Restricts to entries younger than the given age.
      #
      # @param seconds [Integer]
      def younger_than(seconds)
        where(Sequel.lit("created_at > #{AGE_LIMIT_SQL}", seconds))
      end

      # Restricts to entries that have reached the given age: all that `younger_than` leaves out.
      #
      # @param seconds [Integer]
      def expired_after(seconds)
        where(Sequel.lit("created_at <= #{AGE_LIMIT_SQL}", seconds))
      end
    end
  end
end
