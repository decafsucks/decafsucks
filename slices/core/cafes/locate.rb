# frozen_string_literal: true

module Core
  module Cafes
    # Works out the point and the address for a new cafe.
    #
    # It takes up to three inputs:
    #
    # - `place`: free text for where the cafe is. It can be a full street address, a street, a
    #   suburb or town, or a named place such as a market or a building.
    # - `name`: the cafe's name, which can help to find the cafe itself (see `Geocoding::Locate`).
    # - `lat` and `lng`: a given point, which is where the person says the cafe is.
    #
    # The rules:
    #
    # - With no given point, the place is looked up. An exact match (a building or a named place)
    #   gives the point and the address. A street or an area does not, and the cafe then needs a
    #   given point.
    # - With a given point, that is the cafe's point. The address is the looked-up address when the
    #   point is close to an exact match for the place. Otherwise it is the address of what is at
    #   the point.
    # - A failed lookup never blocks a cafe with a given point. The address falls back to the best
    #   text we have.
    #
    # Each address is built from the geocoder's address parts, in one form (see
    # `Geocoding::Result#address_label`).
    class Locate
      include Dry::Monads[:result]
      include Deps[geocoder: "geocoding.locate"]

      # A given point within this many metres of an exact match keeps the match's address. People
      # seldom give the very spot that the geocoder chose.
      KEEP_ADDRESS_WITHIN = 50

      # @param name [String, nil] the cafe's name
      # @param place [String, nil] free text for where the cafe is, from a full address to a suburb.
      #   It is nil, or text with no spaces at its ends that is not blank (see
      #   `Decafsucks::Types::OptionalText`).
      # @param lat [Numeric, nil] the given point's latitude, already checked
      # @param lng [Numeric, nil] the given point's longitude
      #
      # @return [Success(Location), Failure[:not_found], Failure[:unavailable]]
      def call(name:, place:, lat: nil, lng: nil)
        found = look_up(place, name)

        if lat.nil? || lng.nil?
          found.fmap { |area| from_place(area) }
        else
          at_point(lat, lng, found.value_or(nil), place)
        end
      end

      private

      def look_up(place, name)
        return Failure[:not_found] if place.nil?

        geocoder.call(place, name:)
      end

      def from_place(area)
        if area.exact?
          Location.new(lat: area.lat, lng: area.lng, label: area.address_label, area:)
        else
          Location.new(lat: nil, lng: nil, label: nil, area:)
        end
      end

      def at_point(lat, lng, area, place)
        Success(Location.new(lat:, lng:, label: point_label(lat, lng, area, place), area:))
      end

      # When the lookup at the point fails, the fallbacks are the area's name, then the place text,
      # then the point itself (when there is no place text).
      def point_label(lat, lng, area, place)
        if area&.exact? && Decafsucks::Geo.distance(lat, lng, area.lat, area.lng) <= KEEP_ADDRESS_WITHIN
          return area.address_label
        end

        geocoder.at(lat, lng).fmap(&:address_label).value_or(nil) ||
          area&.address_label ||
          place ||
          format("%.5f, %.5f", lat, lng)
      end
    end
  end
end
