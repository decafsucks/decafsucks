# frozen_string_literal: true

module Core
  module Entries
    module Operations
      # Creates a user's entry for a cafe. When the input has a `reckon`, it also updates the user's
      # reckon on the cafe (see {Reckons::Operations::Update}). {CreateWithCafe} calls this too.
      class Create < Core::Operation
        include Deps[
          "entries.contract",
          "repos.cafe_repo",
          "repos.entry_repo",
          update_reckon: "reckons.operations.update"
        ]

        # @return [Success(entry), Failure[:closed], Failure[:invalid, Hash]]
        # @raise [ROM::TupleCountMismatchError] for an unknown cafe
        def call(input, user_id:, cafe_id:)
          step still_open(cafe_repo.get(cafe_id))
          attrs = step validate(contract, input)

          transaction do
            entry = entry_repo.create(user_id:, cafe_id:, visited_on: attrs[:visited_on], note: attrs[:note])
            step update_reckon.call(attrs[:reckon], user_id:, cafe_id:) if attrs.key?(:reckon)

            entry
          end
        end

        private

        # A closed cafe takes no new entries.
        def still_open(cafe)
          cafe.closed_at ? Failure[:closed] : Success(cafe)
        end
      end
    end
  end
end
