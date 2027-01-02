# frozen_string_literal: true

module Core
  module Entries
    module Operations
      # Removes an entry, whoever wrote it. {Delete} calls this after it checks the author.
      #
      # A person may have a reckon only on a cafe that they have an entry for (see
      # {Reckons::Operations::Update}). So when this removes the author's last entry for the cafe, it
      # removes their reckon on the cafe too.
      class Remove < Core::Operation
        include Deps["repos.entry_repo", "repos.reckon_repo"]

        # @return [Success(entry)] the removed entry
        # @raise [ROM::TupleCountMismatchError] for an unknown entry
        def call(entry_id:)
          transaction do
            # When {Cafes::Operations::Merge} moves the entry at the same time, this lock waits for
            # the merge. Then the entry has its new cafe.
            entry = entry_repo.get_locked(entry_id)
            user_id = entry.user_id
            cafe_id = entry.cafe_id

            entry_repo.delete(entry.id)
            reckon_repo.clear(user_id:, cafe_id:) unless entry_repo.any?(user_id:, cafe_id:)

            entry
          end
        end
      end
    end
  end
end
