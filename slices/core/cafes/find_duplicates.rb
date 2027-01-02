# frozen_string_literal: true

module Core
  module Cafes
    # Returns the other cafes that may be the same cafe as an existing one, nearest first (see
    # `CafeRepo#duplicates_of`).
    #
    # Closed cafes are included. So a closed cafe and a new cafe that took its place each list the
    # other.
    class FindDuplicates
      include Deps["repos.cafe_repo"]

      # @return [Array] cafe structs
      # @raise [ROM::TupleCountMismatchError] for an unknown cafe
      def call(cafe_id:)
        cafe_repo.duplicates_of(cafe_repo.get(cafe_id))
      end
    end
  end
end
