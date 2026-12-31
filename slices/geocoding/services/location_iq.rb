# auto_register: false
# frozen_string_literal: true

module Geocoding
  module Services
    # Adapter for LocationIQ (https://locationiq.com), a hosted geocoding service with a
    # Nominatim-style API. It needs an API key.
    #
    # @see https://docs.locationiq.com/docs/search-forward-geocoding
    # @see https://docs.locationiq.com/docs/reverse-geocoding
    class LocationIQ < Service
      URL = "https://us1.locationiq.com/v1"

      # LocationIQ responds with a 404 and this error when no place matches, for search and reverse.
      #
      # @see https://docs.locationiq.com/docs/errors
      NO_MATCH_ERROR = "Unable to geocode"

      # Address keys that can hold the locality, in order of preference.
      #
      # @see https://docs.locationiq.com/docs/address-details
      LOCALITY_KEYS = %w[city town village hamlet].freeze

      # How exact a result is, from the `matchlevel` in the `matchquality` object that search
      # returns when asked with `matchquality=1`. Every other level (neighbourhood, city,
      # postalcode, and so on) is an area.
      #
      # @see https://docs.locationiq.com/docs/match-quality
      MATCH_LEVEL_PRECISIONS = {
        "venue" => "exact",
        "building" => "exact",
        "street" => "street"
      }.freeze

      def initialize(api_key:, url: URL, **)
        super(url:, **)
        @api_key = api_key
      end

      def name = "location_iq"

      def search(query)
        response = get("search", q: query, matchquality: 1)
        return [] if no_match?(response)
        raise failed(response) unless response.success? && response.body.is_a?(Array)

        response.body.map { result(_1) }
      end

      def reverse(lat, lng)
        response = get("reverse", lat: coordinate(lat), lon: coordinate(lng))
        return [] if no_match?(response)
        raise failed(response) unless response.success? && response.body.is_a?(Hash)

        [result(response.body)]
      end

      private

      def default_params = {key: @api_key, format: "json", addressdetails: 1, "accept-language": "en"}

      def no_match?(response)
        response.status == 404 &&
          response.body.is_a?(Hash) &&
          response.body["error"] == NO_MATCH_ERROR
      end

      # Maps one place from a response, from LocationIQ's field names to ours.
      def result(place)
        address = place.fetch("address", {})

        Result.new(
          provider: name,
          display_name: place["display_name"],
          lat: place["lat"],
          lng: place["lon"],
          precision: precision(place, address),
          house_number: address["house_number"],
          street: address["road"],
          suburb: address["suburb"],
          locality: address.values_at(*LOCALITY_KEYS).compact.first,
          region: address["state"],
          postcode: address["postcode"],
          country: address["country"],
          country_code: address["country_code"]&.upcase,
          bounds: bounds(place["boundingbox"])
        )
      end

      # Search results have a `matchquality` object. Reverse results have none, so for those, a
      # house number means an exact place, and a place whose main OpenStreetMap tag is `highway` is
      # a street.
      def precision(place, address)
        level = place.dig("matchquality", "matchlevel")
        return MATCH_LEVEL_PRECISIONS.fetch(level, "area") if level

        if address["house_number"]
          "exact"
        elsif place["class"] == "highway"
          "street"
        else
          "area"
        end
      end

      # The `boundingbox` is four strings: south, north, west, east (minimum latitude, maximum
      # latitude, minimum longitude, maximum longitude), as in Nominatim's output format.
      #
      # @see https://nominatim.org/release-docs/latest/api/Output/
      def bounds(box)
        return unless box.is_a?(Array) && box.length == 4

        south, north, west, east = box
        Bounds.new(south:, north:, west:, east:)
      end
    end
  end
end
