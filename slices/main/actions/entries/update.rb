# frozen_string_literal: true

module Main
  module Actions
    module Entries
      class Update < Authenticated
        include Deps[update_entry: "core.entries.operations.update"]

        def handle(request, response)
          request.params => {id:}
          result = update_entry.call(
            request.params.to_h,
            entry_id: id,
            user_id: actor(request).user.id
          )

          case result
          in Success(entry)
            response.flash[:notice] = "Entry updated."
            response.redirect_to(routes.path(:cafe, id: entry.cafe_id))
          in Failure[:invalid, errors]
            response.status = 422
            response.render(view, id:, errors:)
          end
        end
      end
    end
  end
end
