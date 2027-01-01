# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      # Saves the cafe edit form. A failed save shows the form again.
      class Update < Admin::Action
        include Deps[update_cafe: "core.cafes.operations.update"]

        def handle(request, response)
          request.params => {id:}

          case update_cafe.call(request.params.to_h, cafe_id: id)
          in Success(cafe)
            response.flash[:notice] = "Cafe updated."
            response.redirect_to(routes.path(:admin_cafe, id: cafe.id))
          in Failure[:invalid, errors]
            response.status = 422
            response.render(view, id:, errors:)
          in Failure[:duplicate, other]
            response.status = 422
            response.render(view, id:, duplicate: other)
          end
        end
      end
    end
  end
end
