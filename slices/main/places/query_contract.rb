# auto_register: false
# frozen_string_literal: true

module Main
  module Places
    # Checks a place from a request: a point (`lat` and `lng`), or `near`, an address or place name
    # that a person typed.
    #
    # Both are optional. An action that needs a place must check that the request has one.
    #
    # Actions can use this via `contract Main::Places::QueryContract`.
    class QueryContract < Decafsucks::Contract
      params do
        optional(:lat).filled(Decafsucks::Types::Latitude)
        optional(:lng).filled(Decafsucks::Types::Longitude)
        optional(:near).maybe(:string)
      end

      rule(:lat, :lng).validate(:point)
    end
  end
end
