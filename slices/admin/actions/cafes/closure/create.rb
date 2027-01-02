# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      module Closure
        # Closes a cafe, after the admin confirms it on the {New} page.
        class Create < Admin::Action
          include Deps[close_cafe: "core.cafes.operations.close"]

          def handle(request, response)
            request.params => {cafe_id:}

            cafe = close_cafe.call(cafe_id:).value!

            response.flash[:notice] = "Cafe closed."
            response.redirect_to(routes.path(:admin_cafe, id: cafe.id))
          end
        end
      end
    end
  end
end
