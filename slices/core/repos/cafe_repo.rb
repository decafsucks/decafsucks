# frozen_string_literal: true

module Core
  module Repos
    class CafeRepo < Core::DB::Repo
      # A cafe with the same phonetic name within this many metres is the same cafe.
      DUPLICATE_RADIUS = 500

      # First key of the two-key advisory lock taken by `#lock_name`. It keeps these locks apart
      # from any other advisory locks the app takes.
      FIND_OR_CREATE_LOCK = 1

      # Creates a cafe, with the phonetic key for its name (see `CreateChangeset`), and returns it.
      #
      # @return [Core::Structs::Cafe]
      def create(attrs)
        cafes.changeset(CreateChangeset, attrs).commit
      end

      # Takes a transaction-level advisory lock on the name's phonetic key. Call it inside a
      # transaction, before `#find_by_dmetaphone_near`, so that two requests cannot both create the
      # same cafe. See `Cafes::Operations::Resolve`.
      #
      # @return [void]
      def lock_name(name)
        cafes.dataset.db.get(
          Sequel.function(
            :pg_advisory_xact_lock, FIND_OR_CREATE_LOCK, Sequel.function(:hashtext, Core::Cafes::Dmetaphone.of(name))
          )
        )
      end

      # Returns the cafe. It raises `ROM::TupleCountMismatchError` for an unknown cafe.
      #
      # @return [Core::Structs::Cafe]
      def get(id)
        cafes.by_pk(id).one!
      end

      # Returns up to `limit` cafes with a similar name within `within` metres, nearest first.
      #
      # @return [Array<Core::Structs::Cafe>]
      def similar_near(name:, lat:, lng:, within:, limit:)
        similar(name:, lat:, lng:, within:).limit(limit).to_a
      end

      # Returns the nearest cafe that a cafe with this name at this point would duplicate, or nil.
      #
      # @return [Core::Structs::Cafe, nil]
      def find_by_dmetaphone_near(name:, lat:, lng:)
        similar(name:, lat:, lng:, within: DUPLICATE_RADIUS).first
      end

      private

      # A similar name is the same phonetic key. With `DUPLICATE_RADIUS`, this is the rule for "the
      # same cafe".
      def similar(name:, lat:, lng:, within:)
        cafes
          .where(name_dmetaphone: Core::Cafes::Dmetaphone.of(name))
          .near(lat, lng, within:)
      end
    end
  end
end
