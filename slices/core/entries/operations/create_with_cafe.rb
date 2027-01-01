# frozen_string_literal: true

module Core
  module Entries
    module Operations
      # Creates an entry together with the cafe it is for. This is how the public adds a cafe.
      #
      # The input has the cafe's name, free text for where the cafe is, an optional point, and the
      # entry. The steps go in this order:
      #
      # 1. Validate all the input, so bad input never calls the geocoder.
      # 2. Work out the cafe's point and address, with {Cafes::Locate}. This is outside the
      #    transaction, so a slow geocoder does not hold the transaction (and the cafe lock that
      #    {Cafes::Operations::Resolve} takes) open, and a failed entry does not roll back the
      #    geocoder's cache entries.
      # 3. In one transaction, resolve the cafe (a nearby open cafe with a similar name, or a new
      #    one) and create the entry. If the entry fails, no new cafe is left behind.
      class CreateWithCafe < Core::Operation
        include Deps[
          contract: "entries.with_cafe_contract",
          locate_cafe: "cafes.locate",
          resolve_cafe: "cafes.operations.resolve",
          create_entry: "entries.operations.create"
        ]

        # The entry, its cafe, and whether the cafe was already listed (true) or was added with
        # this entry (false).
        Posted = Data.define(:entry, :cafe, :already_listed)

        # {Cafes::Operations::Resolve} matches only an open cafe. {Create} still fails with
        # `Failure[:closed]` when an admin closes the matched cafe after the match and before the
        # entry is saved.
        #
        # @return [Success(Posted), Failure[:invalid, Hash], Failure[:location, :needs_point],
        #   Failure[:location, :not_found], Failure[:location, :unavailable], Failure[:closed]]
        def call(input, user_id:)
          attrs = step validate(contract, input)
          location = step locate(attrs)

          transaction do
            resolved = step resolve_cafe.call(
              name: attrs[:cafe_name],
              address: location.label,
              lat: location.lat,
              lng: location.lng
            )
            entry = step create_entry.call(entry_input(attrs, resolved), user_id:, cafe_id: resolved.cafe.id)

            Posted.new(entry:, cafe: resolved.cafe, already_listed: resolved.already_listed)
          end
        end

        private

        # On a cafe that was already listed, an empty reckon keeps the person's reckon there. The form
        # did not show that reckon, so the person did not choose to remove it.
        def entry_input(attrs, resolved)
          (resolved.already_listed && attrs[:reckon].nil?) ? attrs.except(:reckon) : attrs
        end

        # Tags the location's failures, so a caller can tell them from the entry's own failures.
        def locate(attrs)
          locate_cafe.call(name: attrs[:cafe_name], place: attrs[:cafe_place], lat: attrs[:cafe_lat], lng: attrs[:cafe_lng])
            .alt_map { |(reason)| [:location, reason] }
            .bind { |location| location.needs_point? ? Failure[:location, :needs_point] : Success(location) }
        end
      end
    end
  end
end
