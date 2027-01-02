# frozen_string_literal: true

module Decafsucks
  module Relations
    class Cafes < Decafsucks::DB::Relation
      EARTH_RADIUS = Decafsucks::Geo::EARTH_RADIUS

      # Length of one degree of latitude, in metres.
      METRES_PER_DEGREE = EARTH_RADIUS * Math::PI / 180

      # Great-circle distance in metres from a point (lat, lng) to each cafe, by the haversine
      # formula. `LEAST` keeps rounding errors from taking `asin` out of its domain.
      HAVERSINE_SQL = <<~SQL.strip
        2 * ? * ASIN(LEAST(1, SQRT(
          POWER(SIN(RADIANS(cafes.lat - ?) / 2), 2) +
          COS(RADIANS(?)) * COS(RADIANS(cafes.lat)) * POWER(SIN(RADIANS(cafes.lng - ?) / 2), 2)
        )))
      SQL

      schema :cafes, infer: true do
        associations do
          has_many :entries
          has_many :reckons
        end
      end

      # Gives `per_page`, `page` and `pager`. A repo sets the page size each time.
      use :pagination

      # Restricts to cafes within the given distance of a point, nearest first.
      #
      # A bounding box on the plain lat and lng columns cuts down the rows first, then the haversine
      # distance gives the exact radius and the order. The box does not wrap across the
      # antimeridian, so a search right beside it can miss cafes on the far side.
      #
      # @param lat [Numeric] latitude in degrees
      # @param lng [Numeric] longitude in degrees
      # @param within [Numeric] radius in metres
      def near(lat, lng, within:)
        lat = Float(lat)
        lng = Float(lng)
        lat_delta = within / METRES_PER_DEGREE
        # Near the poles a degree of longitude shrinks to nothing, so clamp the cosine.
        lng_delta = within / (METRES_PER_DEGREE * [Math.cos(lat * Math::PI / 180), 0.01].max)
        distance = distance_from(lat, lng)

        where(Sequel.lit("cafes.lat BETWEEN ? AND ?", lat - lat_delta, lat + lat_delta))
          .where(Sequel.lit("cafes.lng BETWEEN ? AND ?", lng - lng_delta, lng + lng_delta))
          .where(Sequel.lit("? <= ?", distance, within))
          .order(distance)
      end

      # Adds a `distance` column: the distance in metres from a point to each cafe.
      #
      # @param lat [Numeric] latitude in degrees
      # @param lng [Numeric] longitude in degrees
      def with_distance(lat, lng)
        distance = distance_from(Float(lat), Float(lng))

        select_append(ROM::SQL::Attribute[ROM::SQL::Types::Float].meta(sql_expr: distance).as(:distance))
      end

      # Leaves out cafes that have closed.
      def not_closed
        where(closed_at: nil)
      end

      private

      def distance_from(lat, lng) = Sequel.lit(HAVERSINE_SQL, EARTH_RADIUS, lat, lat, lng)
    end
  end
end
