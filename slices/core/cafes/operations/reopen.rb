# frozen_string_literal: true

module Core
  module Cafes
    module Operations
      # Reopens a closed cafe.
      #
      # While the cafe was closed, a new cafe with a similar name may have opened at its point. Only
      # one open cafe can have a phonetic key at a point (see the
      # `cafes_name_dmetaphone_lat_lng_unique` index). So this fails with the other cafe, and the
      # caller can merge the two cafes (see {Merge}).
      class Reopen < Core::Operation
        include Deps["repos.cafe_repo"]

        # @return [Success(cafe), Failure[:duplicate, cafe]]
        # @raise [ROM::TupleCountMismatchError] for an unknown cafe
        def call(cafe_id:)
          transaction do
            # This takes the row lock before the name lock, in the same order as {Update}.
            cafe = cafe_repo.get_locked(cafe_id)
            # This lock is only for the cafe's phonetic key (see {Resolve}). Another request for the
            # same key waits until the reopen ends.
            cafe_repo.lock_name(cafe.name)
            step ensure_not_taken(cafe)

            cafe_repo.reopen(cafe.id)
          end
        end

        private

        # Fails when another open cafe has the same phonetic key at the same rounded point.
        def ensure_not_taken(cafe)
          other = cafe_repo.find_by_dmetaphone_at(name: cafe.name, lat: cafe.lat, lng: cafe.lng, except_id: cafe.id)

          other ? Failure[:duplicate, other] : Success()
        end
      end
    end
  end
end
