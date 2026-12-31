# frozen_string_literal: true

module Core
  module Cafes
    # Returns existing cafes with a similar name in the area of a new cafe's location, nearest
    # first, so that an entry can go to one of them and not make a duplicate.
    #
    # These are wider than the duplicate rule in {Operations::Resolve}: they cover the whole area of
    # the location, not only `CafeRepo::DUPLICATE_RADIUS`. Both use the same phonetic key and the
    # same `near` scope (see `CafeRepo#similar_near`). Closed cafes are included, so that a caller
    # can say why one cannot take an entry.
    class FindMatches
      include Deps["repos.cafe_repo"]

      # The search radius is the area's own size, from its centre to a corner, kept inside these
      # bounds in metres: wide enough to catch a cafe near an exact address, and not so wide that a
      # whole city's cafes come back.
      MIN_RADIUS = 1_000
      MAX_RADIUS = 10_000

      # The most cafes to return.
      LIMIT = 5

      # @param location [Location]
      # @return [Array] cafe structs
      def call(name:, location:)
        lat, lng = location.centre

        cafe_repo.similar_near(name:, lat:, lng:, within: radius(location), limit: LIMIT)
      end

      private

      def radius(location)
        (location.area&.bounds&.radius || 0).clamp(MIN_RADIUS, MAX_RADIUS)
      end
    end
  end
end
