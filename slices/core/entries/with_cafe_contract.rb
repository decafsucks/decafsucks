# frozen_string_literal: true

module Core
  module Entries
    # Input for an entry together with the cafe it is for. It has the entry fields and rules from
    # {Contract}, plus the cafe's name, free text for where the cafe is, and an optional point (see
    # {Cafes::Locate}).
    #
    # The place text may be blank only when there is a point. A blank place comes out as nil. There
    # is no address field. {Cafes::Locate} works out the address from these.
    class WithCafeContract < Contract
      params do
        required(:cafe_name).filled(Decafsucks::Types::Text)
        required(:cafe_place).maybe(Decafsucks::Types::OptionalText)
        optional(:cafe_lat).maybe(Decafsucks::Types::Latitude)
        optional(:cafe_lng).maybe(Decafsucks::Types::Longitude)
      end

      rule(:cafe_lat, :cafe_lng).validate(:point)

      rule(:cafe_place) do
        key.failure("must be filled") if value.nil? && values[:cafe_lat].nil?
      end
    end
  end
end
