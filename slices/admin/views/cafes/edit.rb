# frozen_string_literal: true

module Admin
  module Views
    module Cafes
      class Edit < Admin::View
        include Deps["repos.cafe_repo"]

        decorate :cafe do |id:|
          cafe_repo.get(id)
        end

        # Values for the form when it is first shown.
        expose :values do |cafe|
          # Points from the database are `BigDecimal`; `to_s("F")` converts it to a presentable
          # decimal string, such as "-37.8136".
          {name: cafe.name, address: cafe.address, lat: cafe.lat.to_s("F"), lng: cafe.lng.to_s("F")}
        end

        decorate :errors, default: {}

        # The other cafe that has a similar name at the same point, after a save that failed for
        # that reason. Nil otherwise.
        decorate :duplicate, as: :cafe, default: nil
      end
    end
  end
end
