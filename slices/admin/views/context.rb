# auto_register: false
# frozen_string_literal: true

module Admin
  module Views
    class Context < Decafsucks::Views::Context
      include Deps[find_current_user: "auth.current_user"]

      def current_user
        find_current_user.call(request.env)
      end

      def rodauth
        request.env["rodauth"]
      end
    end
  end
end
