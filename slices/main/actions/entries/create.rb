# frozen_string_literal: true

module Main
  module Actions
    module Entries
      class Create < Authenticated
        include Deps[create_entry: "core.entries.operations.create_with_cafe"]

        def handle(request, response)
          case create_entry.call(request.params.to_h, user_id: actor(request).user.id)
          in Success(posted)
            response.flash[:notice] = notice(posted)
            response.redirect_to(routes.path(:cafe, id: posted.cafe.id))
          in Failure[:invalid, errors]
            render_form(response, 422, errors)
          in Failure[:location, :needs_point]
            render_form(response, 422, {cafe_place: ["is not exact enough to place the cafe. Add its street address."]})
          in Failure[:location, :not_found]
            render_form(response, 422, {cafe_place: ["could not be found. Check the spelling, or add the suburb or city."]})
          in Failure[:location, :unavailable]
            render_form(response, 503, {}, places_unavailable: true)
          in Failure[:closed]
            # The cafe matched an open cafe, and an admin closed that cafe before the entry was
            # saved.
            render_form(response, 403, {base: ["A cafe with this name near this place has closed, so it cannot take new entries."]})
          end
        end

        private

        def notice(posted)
          if posted.already_listed
            "Entry saved. #{posted.cafe.name} was already on Decaf Sucks, so we added your entry to it."
          else
            "Entry saved."
          end
        end

        # Shows the form again with the given status and errors.
        def render_form(response, status, errors, **)
          response.status = status
          response.render(view, errors:, default_today: false, **)
        end
      end
    end
  end
end
