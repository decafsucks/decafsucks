# frozen_string_literal: true

module Main
  module Actions
    module Entries
      # The location panel for a new cafe on the entry form: an HTML fragment with a map, the
      # address we will save (or a request to put the pin on the cafe), and similar cafes nearby.
      #
      # The front end fetches this as the person types. `core.cafes.locate` gives the location, so
      # the address shown here is the address that the post saves.
      class Location < Authenticated
        include Deps[locate_cafe: "core.cafes.locate"]

        contract Main::Places::CafeLocationContract

        def handle(request, response)
          params = request.params

          unless params.valid?
            response.status = 422
            return response.render(view, error: :invalid)
          end

          name, place, lat, lng = params.to_h.values_at(:cafe_name, :cafe_place, :cafe_lat, :cafe_lng)

          case locate_cafe.call(name:, place:, lat:, lng:)
          in Success(location)
            response.render(view, name:, location:)
          in Failure[:not_found]
            response.render(view, error: :not_found)
          in Failure[:unavailable]
            response.status = 503
            response.render(view, error: :unavailable)
          end
        end

        private

        # The panel is a fragment for a script, so a request without a sign-in gets a 401 and not a
        # redirect to the sign-in page, which the script would show inside the form.
        def require_authentication(request, response)
          halt 401 unless request.env["rodauth"].logged_in?

          super
        end
      end
    end
  end
end
