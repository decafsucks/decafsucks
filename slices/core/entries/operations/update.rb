# frozen_string_literal: true

module Core
  module Entries
    module Operations
      # Updates an entry. When the input has a `reckon`, it also updates the author's reckon on the
      # entry's cafe (see {Reckons::Operations::Update}). Only the author may update an entry. For
      # anyone else, the entry is not found.
      class Update < Core::Operation
        include Deps[
          "entries.contract",
          "repos.entry_repo",
          update_reckon: "reckons.operations.update"
        ]

        # @return [Success(entry), Failure[:invalid, Hash]]
        # @raise [ROM::TupleCountMismatchError] for an unknown entry, or one the user did not write
        def call(input, entry_id:, user_id:)
          entry = entry_repo.get_authored(entry_id, user_id)
          attrs = step validate(contract, input)

          transaction do
            step update_reckon.call(attrs[:reckon], user_id:, cafe_id: entry.cafe_id) if attrs.key?(:reckon)

            entry_repo.update(entry_id, visited_on: attrs[:visited_on], note: attrs[:note])
          end
        end
      end
    end
  end
end
