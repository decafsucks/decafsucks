# frozen_string_literal: true

require "dry/types"

module Decafsucks
  Types = Dry.Types(default: :strict)

  module Types
    # A point on the Earth, in degrees, as it comes from a form or a query string. These are the one
    # place that says what a valid point is. Use them in contracts as `filled(Types::Latitude)`.
    Latitude = Params::Float.constrained(gteq: -90, lteq: 90)
    Longitude = Params::Float.constrained(gteq: -180, lteq: 180)

    # Text from a form, with the spaces at its ends removed. Use it in contracts as
    # `filled(Types::Text)` for text that must not be blank.
    Text = String.constructor { |value| value.is_a?(::String) ? value.strip : value }

    # Text from a form that may be left out, with the spaces at its ends removed. Blank text becomes
    # nil, so nil is the one form of "no text". Use it in contracts as `maybe(Types::OptionalText)`.
    OptionalText = (Nil | String).constructor do |value|
      next value unless value.is_a?(::String)

      value.strip.then { |text| text unless text.empty? }
    end

    # A person's reckon on a cafe: they recommend it, or they say to avoid it. Not giving a reckon is a
    # `nil` value.
    ReckonValue = String.enum("recommend", "avoid")
  end
end
