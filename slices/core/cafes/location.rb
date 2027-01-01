# auto_register: false
# frozen_string_literal: true

module Core
  module Cafes
    # Where a new cafe goes: a point and the address label to save with it. {Locate} makes these.
    #
    # When the place is not exact enough and there is no given point, the point and the label are
    # nil, and the cafe needs a given point before it can be added.
    #
    # @!attribute lat
    #   @return [Numeric, nil]
    # @!attribute lng
    #   @return [Numeric, nil]
    # @!attribute label
    #   @return [String, nil] the address to save, which the server always computes
    # @!attribute area
    #   @return [Geocoding::Result, nil] the geocoder's match for the place text, or nil when there
    #     was none (only possible with a given point)
    Location = Data.define(:lat, :lng, :label, :area) do
      def needs_point? = lat.nil?

      # The point to show on a map: the cafe's point, or the centre of the area when it needs a point.
      def centre
        needs_point? ? [area.lat, area.lng] : [lat, lng]
      end
    end
  end
end
