# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      module Closure
        # Reopens a closed cafe.
        #
        # When another open cafe has a similar name at the same point, the cafe cannot reopen. The
        # admin sees the cafe's page again, with a message that offers to merge the two cafes.
        class Destroy < Admin::Action
          include Deps[
            reopen_cafe: "core.cafes.operations.reopen",
            show_view: "views.cafes.show"
          ]

          def handle(request, response)
            request.params => {cafe_id:}

            result = reopen_cafe.call(cafe_id:)

            case result
            in Success(cafe)
              response.flash[:notice] = "Cafe reopened."
              response.redirect_to(routes.path(:admin_cafe, id: cafe.id))
            in Failure[:duplicate, other]
              response.status = 422
              response.render(show_view, id: cafe_id, reopen_duplicate: other)
            end
          end
        end
      end
    end
  end
end
