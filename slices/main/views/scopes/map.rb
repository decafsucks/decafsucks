# auto_register: false
# frozen_string_literal: true

require "json"

module Main
  module Views
    module Scopes
      # A map drawn by the `map` front-end view.
      #
      # Render it with `scope(:map, pins:).render("shared/map")`, where each pin is a hash with
      # `lat`, `lng`, `label`, and an optional `url` (see `Parts::Cafe#map_pin`).
      #
      # Optional locals:
      #
      # - `bounds:` an area to show (`south`, `north`, `west`, `east`), in place of fitting the
      #   pins.
      # - `movable: true` for a map with one pin that the person can drag, or move with a click. The
      #   front-end view then sends a `map:move` event with the new point.
      class Map < Main::Views::Scope
        # Props for the `map` front-end view, as JSON. The template puts this in an HTML attribute
        # with `<%= %>`, so it is escaped once, as the attribute needs.
        def props
          JSON.generate(
            {tiles: _context.map_tiles, pins:, bounds: _locals[:bounds], movable: _locals[:movable]}.compact
          )
        end
      end
    end
  end
end
