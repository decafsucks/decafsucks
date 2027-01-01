# auto_register: false
# frozen_string_literal: true

require "dry/struct"

module Geocoding
  # The box around a place, in degrees: for a suburb, the suburb's extent; for a building, a small
  # box around it.
  class Bounds < Dry::Struct
    transform_keys(&:to_sym)

    attribute :south, Types::Coercible::Float
    attribute :north, Types::Coercible::Float
    attribute :west, Types::Coercible::Float
    attribute :east, Types::Coercible::Float

    # True when the point is inside the box. The box does not wrap across the antimeridian.
    def include?(lat, lng)
      Float(lat).between?(south, north) && Float(lng).between?(west, east)
    end

    # The distance in metres from the box's centre to a corner.
    def radius
      Decafsucks::Geo.distance(south, west, north, east) / 2
    end
  end
end
