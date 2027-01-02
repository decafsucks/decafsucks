# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      module Deletion
        # Asks the admin to confirm that they want to delete a cafe. The page's form goes to
        # {Create}.
        #
        # A cafe with entries cannot be deleted. The admin goes back to the cafe's page, with a
        # message.
        class New < Admin::Action
          include Deps["repos.cafe_repo"]

          def handle(request, response)
            request.params => {cafe_id:}

            cafe = cafe_repo.get_with_entry_count(cafe_id)

            if cafe.entry_count > 0
              response.flash[:alert] = "#{cafe.name} has entries, so it cannot be deleted."
              return response.redirect_to(routes.path(:admin_cafe, id: cafe.id))
            end

            response.render(view, cafe:)
          end
        end
      end
    end
  end
end
