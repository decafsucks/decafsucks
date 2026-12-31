# frozen_string_literal: true

module Decafsucks
  # Distances on the Earth, in Ruby. The cafes relation has the same formula in SQL (see
  # `Relations::Cafes::HAVERSINE_SQL`), and takes `EARTH_RADIUS` from here.
  module Geo
    # Mean radius of the Earth, in metres.
    EARTH_RADIUS = 6_371_008.8

    module_function

    # Great-circle distance in metres between two points in degrees, by the haversine formula.
    def distance(lat1, lng1, lat2, lng2)
      lat1, lng1, lat2, lng2 = [lat1, lng1, lat2, lng2].map { Float(_1) * Math::PI / 180 }

      a = Math.sin((lat2 - lat1) / 2)**2 +
        Math.cos(lat1) * Math.cos(lat2) * Math.sin((lng2 - lng1) / 2)**2

      2 * EARTH_RADIUS * Math.asin([1, Math.sqrt(a)].min)
    end
  end
end
