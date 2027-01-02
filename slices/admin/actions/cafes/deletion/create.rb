# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      module Deletion
        # Deletes a cafe with no entries, after the admin confirms it on the {New} page. The admin
        # then goes to the cafes list.
        #
        # A cafe with entries cannot be deleted. The admin goes back to the cafe's page, with a
        # message, as on the {New} page.
        class Create < Admin::Action
          include Deps[delete_cafe: "core.cafes.operations.delete"]

          def handle(request, response)
            request.params => {cafe_id:}

            result = delete_cafe.call(cafe_id:)

            case result
            in Success(cafe)
              response.flash[:notice] = "Deleted #{cafe.name} (#{cafe.address})."
              response.redirect_to(routes.path(:admin_cafes))
            in Failure[:has_entries, cafe]
              response.flash[:alert] = "#{cafe.name} has entries, so it cannot be deleted."
              response.redirect_to(routes.path(:admin_cafe, id: cafe.id))
            end
          end
        end
      end
    end
  end
end
