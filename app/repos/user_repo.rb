# frozen_string_literal: true

module Decafsucks
  module Repos
    class UserRepo < Decafsucks::DB::Repo
      # Returns the user for a Rodauth account, with the account's email, or nil.
      #
      # @return [Decafsucks::Structs::User, nil]
      def find_for_account(account_id)
        users
          .where(account_id:)
          .left_join(:account)
          .select_append(accounts[:email])
          .one
      end
    end
  end
end
