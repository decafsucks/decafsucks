# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      module Closure
        # Asks the admin to confirm that they want to close a cafe. The page's form goes to
        # {Create}.
        class New < Admin::Action
          include Deps["repos.cafe_repo"]

          def handle(request, response)
            request.params => {cafe_id:}

            cafe = cafe_repo.get_with_entry_count(cafe_id)

            if cafe.closed_at
              response.flash[:alert] = "#{cafe.name} is already closed."
              return response.redirect_to(routes.path(:admin_cafe, id: cafe.id))
            end

            response.render(view, cafe:)
          end
        end
      end
    end
  end
end
