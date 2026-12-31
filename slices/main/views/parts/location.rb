# auto_register: false
# frozen_string_literal: true

module Main
  module Views
    module Parts
      # Where a new cafe goes. It wraps a `Core::Cafes::Location`.
      class Location < Main::Views::Part
        # The pin for the `map` front-end view: the cafe's point, or the middle of the area when it
        # needs a pin.
        def map_pin
          lat, lng = centre
          {lat: lat.to_f, lng: lng.to_f, label: label || "The cafe"}
        end

        # The area for the map to show when the cafe needs a pin, so the person can find the cafe in
        # it. Nil otherwise, and the map centres on the pin.
        def map_bounds
          area.bounds&.to_h if needs_point?
        end
      end
    end
  end
end
