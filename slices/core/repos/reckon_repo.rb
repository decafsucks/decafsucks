# frozen_string_literal: true

module Core
  module Repos
    class ReckonRepo < Core::DB::Repo
      # Sets the user's reckon on the cafe. It replaces the reckon that the user has there, if any.
      #
      # @return [void]
      def set(user_id:, cafe_id:, value:)
        reckons.command(:upsert).call(user_id:, cafe_id:, value:)
      end

      # Removes the user's reckon on the cafe, if they have one.
      #
      # @return [void]
      def clear(user_id:, cafe_id:)
        reckons.where(user_id:, cafe_id:).delete
      end
    end
  end
end
