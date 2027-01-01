# frozen_string_literal: true

module Core
  module Entries
    module Operations
      # Deletes an entry. Only its author may delete it. For anyone else, the entry is not found.
      #
      # {Remove} deletes the entry, and it removes the author's reckon on the cafe when needed.
      class Delete < Core::Operation
        include Deps[
          "repos.entry_repo",
          remove_entry: "entries.operations.remove"
        ]

        # @return [Success(entry)] the deleted entry
        # @raise [ROM::TupleCountMismatchError] for an unknown entry, or one the user did not write
        def call(entry_id:, user_id:)
          entry = entry_repo.get_authored(entry_id, user_id)

          step remove_entry.call(entry_id: entry.id)
        end
      end
    end
  end
end
