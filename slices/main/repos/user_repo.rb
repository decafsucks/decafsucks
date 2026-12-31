# frozen_string_literal: true

module Main
  module Repos
    class UserRepo < Main::DB::Repo
      # Returns the user. It raises `ROM::TupleCountMismatchError` for an unknown user.
      #
      # @return [Main::Structs::User]
      def get(id)
        users.by_pk(id).one!
      end

      # Returns the users who have entries for the cafe and no notes for it, sorted by name.
      #
      # @return [Array<Main::Structs::User>]
      def logged_without_note(cafe_id)
        for_cafe = entries.where(cafe_id:)

        users
          .where(id: for_cafe.select(:user_id).dataset)
          .exclude(id: for_cafe.noted.select(:user_id).dataset)
          .order(:name)
          .to_a
      end
    end
  end
end
