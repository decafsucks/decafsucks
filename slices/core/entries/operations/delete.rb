# frozen_string_literal: true

module Core
  module Entries
    module Operations
      # Deletes an entry. Only its author may delete it. For anyone else, the entry is not found.
      #
      # A person may have a reckon only on a cafe that they have an entry for (see
      # {Reckons::Operations::Update}). So when this deletes the author's last entry for the cafe, it
      # removes their reckon on the cafe too.
      class Delete < Core::Operation
        include Deps["repos.entry_repo", "repos.reckon_repo"]

        # @return [Success(entry)] the deleted entry
        # @raise [ROM::TupleCountMismatchError] for an unknown entry, or one the user did not write
        def call(entry_id:, user_id:)
          entry = entry_repo.get_authored(entry_id, user_id)
          cafe_id = entry.cafe_id

          transaction do
            entry_repo.delete(entry.id)
            reckon_repo.clear(user_id:, cafe_id:) unless entry_repo.any?(user_id:, cafe_id:)
          end

          entry
        end
      end
    end
  end
end
