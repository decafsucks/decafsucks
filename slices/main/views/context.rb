# auto_register: false
# frozen_string_literal: true

module Main
  module Views
    class Context < Decafsucks::Views::Context
      include Deps[find_current_user: "auth.current_user"]

      def signed_in?
        !current_user.nil?
      end

      def current_user
        find_current_user.call(request.env)
      end

      # Returns true if the signed-in user can use the admin area (see the `admin` slice).
      def admin?
        signed_in? && current_user.admin
      end

      # Returns true if the user is the signed-in user.
      def current_user?(user)
        signed_in? && current_user.id == user.id
      end

      def rodauth
        request.env["rodauth"]
      end
    end
  end
end
