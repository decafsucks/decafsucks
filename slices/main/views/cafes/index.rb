# frozen_string_literal: true

module Main
  module Views
    module Cafes
      class Index < Main::View
        include Deps["repos.cafe_repo"]

        # The place the person typed, to fill the search form again.
        expose :near, default: nil

        # The geocoder's name for the place, or nil when the search is by a point.
        expose :place_name, default: nil

        # Why there are no results to show, or nil.
        expose :error, default: nil

        # True when there is a point to search near.
        expose :searched do |lat: nil, lng: nil|
          !lat.nil? && !lng.nil?
        end

        decorate :cafes do |searched, lat: nil, lng: nil|
          searched ? cafe_repo.near(lat, lng) : []
        end
      end
    end
  end
end
