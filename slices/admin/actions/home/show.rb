# frozen_string_literal: true

module Admin
  module Actions
    module Home
      # Sends an admin to the cafes list. The admin area has no home page of its own.
      #
      # This is an action and not a router redirect, so that the admin check in `Admin::Action` runs
      # first. A user who is not an admin gets the 404 page here too.
      class Show < Admin::Action
        def handle(*, response)
          response.redirect_to(routes.path(:admin_cafes))
        end
      end
    end
  end
end
