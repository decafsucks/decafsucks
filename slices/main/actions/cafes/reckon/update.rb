# frozen_string_literal: true

module Main
  module Actions
    module Cafes
      module Reckon
        # Sets the signed-in user's reckon on a cafe, or removes it when the `reckon` param is empty.
        class Update < Authenticated
          include Deps[update_reckon: "core.reckons.operations.update"]

          def handle(request, response)
            request.params => {cafe_id:}

            case update_reckon.call(request.params[:reckon], user_id: actor(request).user.id, cafe_id:)
            in Success(_)
              response.flash[:notice] = "Saved your reckoning."
            in Failure[:no_entry]
              response.flash[:alert] = "Log this cafe before you say what you reckon."
            in Failure[:invalid]
              response.flash[:alert] = "That is not a choice we know."
            end

            response.redirect_to(routes.path(:cafe, id: cafe_id))
          end
        end
      end
    end
  end
end
