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

      # Moves all of a cafe's reckons to another cafe. A person may have only one reckon on a cafe.
      # So when a person has a reckon on both cafes, the one on `to_cafe_id` stays, and this deletes
      # the other.
      #
      # @return [void]
      def move(from_cafe_id:, to_cafe_id:)
        reckons
          .where(cafe_id: from_cafe_id)
          .where(user_id: reckons.where(cafe_id: to_cafe_id).select(:user_id).dataset)
          .delete

        reckons.where(cafe_id: from_cafe_id).update(cafe_id: to_cafe_id)
      end

      # Removes the user's reckon on the cafe, if they have one.
      #
      # @return [void]
      def clear(user_id:, cafe_id:)
        reckons.where(user_id:, cafe_id:).delete
      end

      # Removes every reckon on the cafe.
      #
      # @return [void]
      def clear_for_cafe(cafe_id)
        reckons.where(cafe_id:).delete
      end
    end
  end
end
