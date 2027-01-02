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
      # The update fails only when another cafe has a similar name at the same point. The cafes
      # table has a unique index for this rule. It rounds each point to 4 decimal places, which is
      # about 10 meters.
      class Update < Core::Operation
        include Deps["cafes.contract", "repos.cafe_repo"]

        # This takes the same advisory lock on the phonetic key as {Resolve}, and then looks for
        # another cafe with that key at the same rounded point. No other request can add such a cafe
        # between the lookup and the update, so the unique index is only a backstop. The duplicate
        # failure has the other cafe.
        #
        # @return [Success(cafe), Failure[:invalid, Hash], Failure[:duplicate, cafe]]
        # @raise [ROM::TupleCountMismatchError] for an unknown cafe
        def call(input, cafe_id:)
          cafe = cafe_repo.get(cafe_id)
          attrs = step validate(contract, input)

          transaction do
            cafe_repo.lock_name(attrs[:name])
            step not_taken(attrs, cafe_id: cafe.id)

            cafe_repo.update(cafe.id, attrs)
          end
        end

        private

        # Another cafe with the same phonetic key at the same rounded point takes that point.
        def not_taken(attrs, cafe_id:)
          other = cafe_repo.find_by_dmetaphone_at(name: attrs[:name], lat: attrs[:lat], lng: attrs[:lng], except_id: cafe_id)

          other ? Failure[:duplicate, other] : Success()
        end
      end
    end
  end
end
