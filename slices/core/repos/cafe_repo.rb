# frozen_string_literal: true

module Core
  module Repos
    class CafeRepo < Core::DB::Repo
      # A cafe with the same phonetic name within this many metres is the same cafe.
      DUPLICATE_RADIUS = 500

      # First key of the two-key advisory lock taken by `#lock_name`. It keeps these locks apart
      # from any other advisory locks the app takes.
      FIND_OR_CREATE_LOCK = 1

      # Adds the phonetic key for the cafe's name to a tuple. `#create` and `#update` both use it, so
      # a new cafe and a renamed cafe get their key in the same way.
      ADD_NAME_DMETAPHONE = ->(tuple) { tuple.merge(name_dmetaphone: Core::Cafes::Dmetaphone.of(tuple[:name])) }

      # Creates a cafe, with the phonetic key for its name, and returns it.
      #
      # @return [Core::Structs::Cafe]
      def create(attrs)
        cafes.changeset(:create, attrs).map(&ADD_NAME_DMETAPHONE).commit
      end

      # Updates a cafe, with the phonetic key for its new name, and returns it.
      #
      # @return [Core::Structs::Cafe]
      def update(id, attrs)
        cafes.by_pk(id).changeset(:update, attrs).map(&ADD_NAME_DMETAPHONE).commit
      end

      # Closes the cafe, and returns it. A cafe that is already closed keeps the time that it
      # closed.
      #
      # @return [Core::Structs::Cafe]
      def close(id)
        cafes.by_pk(id).changeset(:update, closed_at: Sequel.function(:coalesce, :closed_at, NOW_UTC_SQL)).commit
      end

      # Reopens the cafe, and returns it.
      #
      # @return [Core::Structs::Cafe]
      def reopen(id)
        cafes.by_pk(id).changeset(:update, closed_at: nil).commit
      end

      # Deletes a cafe. It fails with a foreign key error while the cafe has an entry or a reckon.
      #
      # @return [void]
      def delete(id)
        cafes.by_pk(id).delete
      end

      # Locks the cafes' rows until the transaction ends. Call it inside a transaction. It locks the
      # rows in the order of their ids, so two calls that share a cafe cannot each wait for the
      # other forever.
      #
      # This lock is stronger than the lock from `#get_locked`. While a cafe's row has this lock, a
      # new entry or reckon for the cafe waits for the lock. See {Cafes::Operations::Merge}.
      #
      # @return [void]
      def lock_against_new_entries(ids)
        cafes.where(id: ids).order(:id).select(:id).lock.to_a
      end

      # Takes a transaction-level advisory lock on the name's phonetic key. Call it inside a
      # transaction, before `#find_by_dmetaphone_near` or `#find_by_dmetaphone_at`, so that two
      # requests cannot both give open cafes the same key at the same place. See
      # {Cafes::Operations::Resolve}, {Cafes::Operations::Update}, and {Cafes::Operations::Reopen}.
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

      # Returns the cafe, and locks its row until the transaction ends. Call it inside a
      # transaction.
      #
      # The lock stops another request from changing the cafe until the transaction ends. It does
      # not stop a new entry or reckon for the cafe (see `#lock_against_new_entries`). An operation
      # that also calls `#lock_name` calls this first, so that two such operations cannot each wait
      # for the other forever. See {Cafes::Operations::Update} and {Cafes::Operations::Reopen}.
      #
      # When another request deletes the cafe at the same time, this waits for it, and then raises
      # as for an unknown cafe.
      #
      # @return [Core::Structs::Cafe]
      # @raise [ROM::TupleCountMismatchError] for an unknown cafe
      def get_locked(id)
        cafes.by_pk(id).lock(mode: :no_key_update).one!
      end

      # Returns up to `limit` open cafes with a similar name within `within` metres, nearest first.
      #
      # @return [Array<Core::Structs::Cafe>]
      def similar_near(name:, lat:, lng:, within:, limit:)
        similar(name:, lat:, lng:, within:).not_closed.limit(limit).to_a
      end

      # Returns the nearest open cafe that a cafe with this name at this point would duplicate, or
      # nil. A closed cafe is not a duplicate.
      #
      # @return [Core::Structs::Cafe, nil]
      def find_by_dmetaphone_near(name:, lat:, lng:)
        similar(name:, lat:, lng:, within: DUPLICATE_RADIUS).not_closed.first
      end

      # Returns the open cafe that has this name's phonetic key at this point, or nil. It leaves out
      # the cafe with `except_id`. It finds the cafe that the `cafes_name_dmetaphone_lat_lng_unique`
      # index would find. So it looks only at open cafes, and compares the point in the same way as
      # the index.
      #
      # @return [Core::Structs::Cafe, nil]
      def find_by_dmetaphone_at(name:, lat:, lng:, except_id:)
        cafes
          .not_closed
          .where(name_dmetaphone: Core::Cafes::Dmetaphone.of(name))
          .where(index_round(:lat) => index_round(Sequel.cast(lat, :numeric)))
          .where(index_round(:lng) => index_round(Sequel.cast(lng, :numeric)))
          .exclude(id: except_id)
          .first
      end

      # Returns the other cafes that the cafe duplicates, nearest first. These have the cafe's
      # stored phonetic key, within `DUPLICATE_RADIUS`. They include closed cafes.
      #
      # @return [Array<Core::Structs::Cafe>]
      def duplicates_of(cafe)
        same_key_near(cafe.name_dmetaphone, lat: cafe.lat, lng: cafe.lng, within: DUPLICATE_RADIUS)
          .exclude(id: cafe.id)
          .to_a
      end

      private

      # A similar name is the same phonetic key (see `#same_key_near`).
      def similar(name:, lat:, lng:, within:)
        same_key_near(Core::Cafes::Dmetaphone.of(name), lat:, lng:, within:)
      end

      # Cafes with the phonetic key within `within` metres, nearest first. With `DUPLICATE_RADIUS`,
      # this is the rule for "the same cafe".
      def same_key_near(name_dmetaphone, lat:, lng:, within:)
        cafes
          .where(name_dmetaphone:)
          .near(lat, lng, within:)
      end

      # Rounds a coordinate to 4 decimal places, in the same way as the unique index.
      def index_round(expression)
        Sequel.function(:round, expression, 4)
      end
    end
  end
end
