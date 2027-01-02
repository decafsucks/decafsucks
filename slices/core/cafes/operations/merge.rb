# frozen_string_literal: true

module Core
  module Cafes
    module Operations
      # Merges one cafe into another. It moves all of the merged cafe's entries and reckons to the
      # kept cafe, and then deletes the merged cafe. The kept cafe does not change.
      #
      # When a person has a reckon on both cafes, the reckon on the kept cafe stays.
      #
      # This does not check that the two cafes are duplicates. The caller decides that.
      class Merge < Core::Operation
        include Deps["repos.cafe_repo", "repos.entry_repo", "repos.reckon_repo"]

        # The kept cafe, the merged cafe as it was before the merge, and the number of entries that
        # moved.
        Merged = Data.define(:into_cafe, :merged_cafe, :entry_count)

        # @param cafe_id [Integer] the cafe to merge and delete
        # @param into_cafe_id [Integer] the cafe to keep
        #
        # @return [Success(Merged), Failure[:same_cafe]]
        # @raise [ROM::TupleCountMismatchError] for an unknown cafe
        def call(cafe_id:, into_cafe_id:)
          transaction do
            # A request that adds an entry or a reckon to either cafe waits for this lock, so the
            # merge moves everything. In rare cases, Postgres stops a deadlock between the merge and
            # such a request with an error. No data is wrong after it.
            cafe_repo.lock_against_new_entries([cafe_id, into_cafe_id])
            merged_cafe = cafe_repo.get(cafe_id)
            into_cafe = cafe_repo.get(into_cafe_id)
            step ensure_different(merged_cafe, into_cafe)

            # All of the entries move. So each person with a reckon on the kept cafe still has an
            # entry for it (see {Reckons::Operations::Update}).
            entry_count = entry_repo.move(from_cafe_id: merged_cafe.id, to_cafe_id: into_cafe.id)
            reckon_repo.move(from_cafe_id: merged_cafe.id, to_cafe_id: into_cafe.id)
            cafe_repo.delete(merged_cafe.id)

            Merged.new(into_cafe:, merged_cafe:, entry_count:)
          end
        end

        private

        def ensure_different(merged_cafe, into_cafe)
          (merged_cafe.id == into_cafe.id) ? Failure[:same_cafe] : Success()
        end
      end
    end
  end
end
