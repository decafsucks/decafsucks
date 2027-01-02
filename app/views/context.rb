# auto_register: false
# frozen_string_literal: true

module Decafsucks
  module Views
    # The base class for the view context of each web slice, such as `Main::Views::Context`.
    #
    # Contains shared logic for views across multiple slices.
    class Context < Hanami::View::Context
      # The tile source for maps: a Leaflet URL template and credit line (shown as HTML).
      MAP_TILES = {
        url: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
      }.freeze

      def map_tiles = MAP_TILES
    end
  end
end
