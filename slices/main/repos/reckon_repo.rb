# frozen_string_literal: true

module Main
  module Repos
    class ReckonRepo < Main::DB::Repo
      # Returns the user's reckon on the cafe, such as "recommend", or nil.
      #
      # @return [String, nil]
      def value_for(user_id:, cafe_id:)
        reckons.where(user_id:, cafe_id:).pluck(:value).first
      end

      # Returns the user's reckons on the given cafes, as a hash of reckon by cafe id.
      #
      # @return [Hash{Integer => String}]
      def values_for_cafes(user_id:, cafe_ids:)
        reckons.where(user_id:, cafe_id: cafe_ids).pluck(:cafe_id, :value).to_h
      end
    end
  end
end
