# auto_register: false
# frozen_string_literal: true

require "dry/validation"

module Decafsucks
  # Base class for contracts that check a point from a request.
  #
  # `Types::Latitude` and `Types::Longitude` check each value. The `:point` macro adds the rule for
  # the pair: give both, or neither. Use it as `rule(:lat, :lng).validate(:point)`, with the keys
  # for the latitude and the longitude, in that order.
  class Contract < Dry::Validation::Contract
    register_macro(:point) do
      lat_key, lng_key = keys

      if values[lat_key].nil? != values[lng_key].nil?
        base.failure("needs both a latitude and a longitude")
      end
    end
  end
end
