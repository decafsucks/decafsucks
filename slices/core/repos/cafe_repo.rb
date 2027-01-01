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

      # Takes a transaction-level advisory lock on the name's phonetic key. Call it inside a
      # transaction, before `#find_by_dmetaphone_near` or `#find_by_dmetaphone_at`, so that two
      # requests cannot both give cafes the same key at the same place. See
      # `Cafes::Operations::Resolve` and `Cafes::Operations::Update`.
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

      # Returns the cafe that has this name's phonetic key at this point, or nil. It leaves out the
      # cafe with `except_id`. It compares the point in the same way as the unique index on
      # `(name_dmetaphone, round(lat, 4), round(lng, 4))`.
      #
      # @return [Core::Structs::Cafe, nil]
      def find_by_dmetaphone_at(name:, lat:, lng:, except_id:)
        cafes
          .where(name_dmetaphone: Core::Cafes::Dmetaphone.of(name))
          .where(index_round(:lat) => index_round(Sequel.cast(lat, :numeric)))
          .where(index_round(:lng) => index_round(Sequel.cast(lng, :numeric)))
          .exclude(id: except_id)
          .first
      end

      private

      # A similar name is the same phonetic key. With `DUPLICATE_RADIUS`, this is the rule for "the
      # same cafe".
      def similar(name:, lat:, lng:, within:)
        cafes
          .where(name_dmetaphone: Core::Cafes::Dmetaphone.of(name))
          .near(lat, lng, within:)
      end

      # Rounds a coordinate to 4 decimal places, in the same way as the unique index.
      def index_round(expression)
        Sequel.function(:round, expression, 4)
      end
    end
  end
end
