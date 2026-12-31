# frozen_string_literal: true

module Main
  module Actions
    module Cafes
      module Entries
        class Create < Authenticated
          include Deps[create_entry: "core.entries.operations.create"]

          def handle(request, response)
            request.params => {cafe_id:}
            result = create_entry.call(
              request.params.to_h,
              user_id: actor(request).user.id,
              cafe_id:
            )

            case result
            in Success(entry)
              response.flash[:notice] = "Entry saved."
              response.redirect_to(routes.path(:cafe, id: entry.cafe_id))
            in Failure[:closed]
              response.status = 403
              response.render(view, cafe_id:)
            in Failure[:invalid, errors]
              response.status = 422
              response.render(view, cafe_id:, errors:, default_today: false)
            end
          end
        end
      end
    end
  end
end
