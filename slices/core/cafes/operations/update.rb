# frozen_string_literal: true

module Core
  module Cafes
    module Operations
      # Updates a cafe's name, address, and point. The cafe's phonetic key follows the new name (see
      # `CafeRepo#update`).
      #
      # The update can put a cafe near another cafe with a similar name. {Resolve} treats two such
      # cafes as one, because it matches a new entry to a cafe that is already listed. An edit is
      # different, because two real cafes with similar names can be near each other, such as two
      # branches of one chain.
      #
      # The update of an open cafe fails when another open cafe has a similar name at the same
      # point. The `cafes_name_dmetaphone_lat_lng_unique` index has this rule. It rounds each point
      # to 4 decimal places, which is about 10 meters.
      class Update < Core::Operation
        include Deps["cafes.contract", "repos.cafe_repo"]

        # @return [Success(cafe), Failure[:invalid, Hash], Failure[:duplicate, cafe]]
        # @raise [ROM::TupleCountMismatchError] for an unknown cafe, when the input is valid
        def call(input, cafe_id:)
          attrs = step validate(contract, input)

          transaction do
            # This lock stops {Reopen} from opening the cafe until the update ends.
            cafe = cafe_repo.get_locked(cafe_id)
            # This lock is only for the new name's phonetic key (see {Resolve}). Another request for
            # the same key waits until the update ends.
            cafe_repo.lock_name(attrs[:name])
            step ensure_not_taken(cafe, attrs)

            cafe_repo.update(cafe.id, attrs)
          end
        end

        private

        # Fails when the cafe is open, and another open cafe has the same phonetic key at the same
        # rounded point.
        def ensure_not_taken(cafe, attrs)
          return Success() if cafe.closed_at

          other = cafe_repo.find_by_dmetaphone_at(name: attrs[:name], lat: attrs[:lat], lng: attrs[:lng], except_id: cafe.id)

          other ? Failure[:duplicate, other] : Success()
        end
      end
    end
  end
end
