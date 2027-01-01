# auto_register: false
# frozen_string_literal: true

module Main
  module Places
    # Checks the request for the location panel on the entry form: the new cafe's fields, with the
    # names the form uses, so the panel can send the form's own values. Every field is optional,
    # because the panel shows what it can while the person types. The post itself is checked by
    # `core` (see `Core::Entries::WithCafeContract`).
    class CafeLocationContract < Decafsucks::Contract
      params do
        optional(:cafe_name).maybe(Decafsucks::Types::OptionalText)
        optional(:cafe_place).maybe(Decafsucks::Types::OptionalText)
        optional(:cafe_lat).maybe(Decafsucks::Types::Latitude)
        optional(:cafe_lng).maybe(Decafsucks::Types::Longitude)
      end

      rule(:cafe_lat, :cafe_lng).validate(:point)
    end
  end
end
