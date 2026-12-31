# frozen_string_literal: true

module Core
  module Reckons
    module Operations
      # Sets a user's reckon on a cafe, or removes it.
      #
      # A person may have a reckon only on a cafe that they have an entry for. The other half of this
      # rule is in {Entries::Operations::Delete}, which removes the reckon with the person's last
      # entry for the cafe.
      class Update < Core::Operation
        include Deps["repos.cafe_repo", "repos.entry_repo", "repos.reckon_repo"]

        # @param value [String, nil] "recommend" or "avoid". Nil or an empty string removes the reckon.
        #
        # @return [Success(String), Success(nil), Failure[:invalid], Failure[:no_entry]]
        # @raise [ROM::TupleCountMismatchError] for an unknown cafe
        def call(value, user_id:, cafe_id:)
          cafe_repo.get(cafe_id)
          value = nil if value.to_s.empty?

          if value.nil?
            reckon_repo.clear(user_id:, cafe_id:)
          else
            step known(value)
            step has_entry(user_id:, cafe_id:)
            reckon_repo.set(user_id:, cafe_id:, value:)
          end

          value
        end

        private

        def known(value)
          Decafsucks::Types::ReckonValue.valid?(value) ? Success(value) : Failure[:invalid]
        end

        def has_entry(user_id:, cafe_id:)
          entry_repo.any?(user_id:, cafe_id:) ? Success() : Failure[:no_entry]
        end
      end
    end
  end
end
