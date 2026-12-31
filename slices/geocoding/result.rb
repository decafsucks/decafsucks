# auto_register: false
# frozen_string_literal: true

require "dry/struct"

module Geocoding
  # A place from a geocoding service.
  #
  # The address parts are nil when the service does not give them.
  class Result < Dry::Struct
    transform_keys(&:to_sym)

    # How exact a result is. Each adapter maps its service's answer to one of these:
    #
    # - `exact`: a building, an address with a house number, or a named place such as a cafe.
    # - `street`: a street, with no house number.
    # - `area`: anything larger, such as a suburb, a city, or a postcode.
    #
    # Only an `exact` result is precise enough to place a cafe on its own.
    PRECISIONS = %w[exact street area].freeze

    # The name of the service that gave this result, such as "location_iq".
    attribute :provider, Types::String
    # The service's own text for the place. Use `address_label` to show or save an address: each
    # service writes this text in its own way, and it can start with the name of a business.
    attribute :display_name, Types::String
    attribute :lat, Types::Coercible::Decimal
    attribute :lng, Types::Coercible::Decimal

    # One of `PRECISIONS`. An adapter that cannot tell leaves the default, `area`, which is the safe
    # choice: the person then puts a pin on the map.
    attribute :precision, Types::String.default("area").enum(*PRECISIONS)

    attribute :house_number, Types::String.optional.default(nil)
    # The street name, with no house number.
    attribute :street, Types::String.optional.default(nil)
    # The part of a city or town, such as "Carlton" in Melbourne.
    attribute :suburb, Types::String.optional.default(nil)
    # The city, town, or village.
    attribute :locality, Types::String.optional.default(nil)
    # The state or similar first-level area.
    attribute :region, Types::String.optional.default(nil)
    attribute :postcode, Types::String.optional.default(nil)
    # The country's name.
    attribute :country, Types::String.optional.default(nil)
    # ISO 3166-1 alpha-2 code, in upper case.
    attribute :country_code, Types::String.optional.default(nil)

    # The box around the place.
    attribute :bounds, Bounds.optional.default(nil)

    def exact? = precision == "exact"

    # The address to show and to save for the place, built from its address parts, so that every
    # service gives the same form:
    #
    #   114 Berkeley Street, Carlton, Melbourne, Victoria 3053, Australia
    #
    # Parts that the service did not give are left out, and a place whose suburb and city have the
    # same name is named once. It has no name of a business. With no parts at all, it is the
    # service's `display_name`.
    def address_label
      parts = [
        ([house_number, street].compact.join(" ") if street),
        suburb,
        (locality unless locality == suburb),
        [region, postcode].compact.join(" "),
        country
      ].compact.reject(&:empty?)

      parts.empty? ? display_name : parts.join(", ")
    end
  end
end
