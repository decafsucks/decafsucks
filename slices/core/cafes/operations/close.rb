# frozen_string_literal: true

module Core
  module Cafes
    module Operations
      # Closes a cafe. A cafe that is already closed keeps the time that it closed.
      #
      # People cannot add entries to a closed cafe. {Resolve} does not match a closed cafe, so a new
      # cafe with a similar name can take its place. {Reopen} opens the cafe again.
      class Close < Core::Operation
        include Deps["repos.cafe_repo"]

        # @return [Success(cafe)]
        # @raise [ROM::TupleCountMismatchError] for an unknown cafe
        def call(cafe_id:)
          transaction do
            cafe = cafe_repo.get_locked(cafe_id)

            cafe_repo.close(cafe.id)
          end
        end
      end
    end
  end
end
