# frozen_string_literal: true

module Core
  module Cafes
    module Operations
      # Deletes a cafe that has no entries. It fails for a cafe with entries.
      #
      # A cafe with no entries is unlikely to have reckons, but this deletes any that remain.
      class Delete < Core::Operation
        include Deps["repos.cafe_repo", "repos.entry_repo", "repos.reckon_repo"]

        # @return [Success(cafe), Failure[:has_entries, cafe]] the deleted cafe, or the cafe that
        #   has entries
        # @raise [ROM::TupleCountMismatchError] for an unknown cafe
        def call(cafe_id:)
          transaction do
            # A request that adds an entry or a reckon to the cafe waits for this lock. After the
            # delete, that request fails, because the cafe is gone.
            cafe_repo.lock_against_new_entries([cafe_id])
            cafe = cafe_repo.get(cafe_id)
            step ensure_no_entries(cafe)

            reckon_repo.clear_for_cafe(cafe.id)
            cafe_repo.delete(cafe.id)

            cafe
          end
        end

        private

        def ensure_no_entries(cafe)
          entry_repo.any_for_cafe?(cafe.id) ? Failure[:has_entries, cafe] : Success()
        end
      end
    end
  end
end
