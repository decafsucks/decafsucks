# frozen_string_literal: true

module Core
  module Cafes
    # Input for a cafe's name, address, and point. The point is a latitude and a longitude.
    class Contract < Decafsucks::Contract
      params do
        required(:name).filled(Decafsucks::Types::Text)
        required(:address).filled(Decafsucks::Types::Text)
        required(:lat).filled(Decafsucks::Types::Latitude)
        required(:lng).filled(Decafsucks::Types::Longitude)
      end

      rule(:lat, :lng).validate(:point)
    end
  end
end
