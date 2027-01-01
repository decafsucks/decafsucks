# frozen_string_literal: true

module Core
  module Cafes
    module Operations
      # Returns the cafe for a name, address, and point. This is a nearby open cafe with the same
      # phonetic name when there is one, so no duplicate is made. Otherwise it creates the cafe.
      #
      # A closed cafe is not a match. So a new cafe can take the place of a closed cafe with a
      # similar name, even at the same address.
      #
      # It takes a place that is already located, and does not geocode. Callers run it inside their
      # transaction, so the geocoder must be called before that (see
      # {Entries::Operations::CreateWithCafe}).
      class Resolve < Core::Operation
        include Deps["repos.cafe_repo"]

        # The cafe, and whether it was already listed (true) or has just been created (false).
        Resolved = Data.define(:cafe, :already_listed)

        # To stop two requests from both creating the same cafe, this takes a transaction-level
        # advisory lock on the phonetic key before it looks for a match. A second request for the
        # same key waits until the first commits, and then finds its cafe.
        #
        # The `cafes_name_dmetaphone_lat_lng_unique` index is only a backstop. It covers only open
        # cafes, as the lookup does. Two cafes that round to the same 4 decimal places are well
        # within `CafeRepo::DUPLICATE_RADIUS`, so under the lock the lookup always finds such an
        # open cafe before the insert can reach the index.
        #
        # @return [Success(Resolved)]
        def call(name:, address:, lat:, lng:)
          transaction do
            cafe_repo.lock_name(name)

            if (cafe = cafe_repo.find_by_dmetaphone_near(name:, lat:, lng:))
              Resolved.new(cafe:, already_listed: true)
            else
              Resolved.new(cafe: cafe_repo.create(name:, address:, lat:, lng:), already_listed: false)
            end
          end
        end
      end
    end
  end
end
