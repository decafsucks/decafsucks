# frozen_string_literal: true

module Main
  module Actions
    module Cafes
      # Finds cafes near a point (`lat` and `lng`) or near a place (`near`, an address or place
      # name). With neither, it shows the search form. A point wins when both are given.
      class Index < Main::Action
        include Deps[locate: "geocoding.locate"]

        contract Main::Places::QueryContract

        def handle(request, response)
          params = request.params

          unless params.valid?
            response.status = 422
            return response.render(view, error: :invalid_point)
          end

          case params.to_h
          in {lat:, lng:}
            response.render(view, lat:, lng:)
          in {near: /\S/ => near}
            search_near(response, near)
          else
            response.render(view)
          end
        end

        private

        def search_near(response, near)
          case locate.call(near)
          in Success(place)
            response.render(view, near:, lat: place.lat, lng: place.lng, place_name: place.address_label)
          in Failure[:not_found]
            response.render(view, near:, error: :place_not_found)
          in Failure[:unavailable]
            response.status = 503
            response.render(view, near:, error: :geocoder_unavailable)
          end
        end
      end
    end
  end
end
