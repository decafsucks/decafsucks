# auto_register: false
# frozen_string_literal: true

require "json"

module Admin
  module Views
    module Scopes
      # A map drawn by the `map` front-end view. It is a smaller copy of `Main::Views::Scopes::Map`,
      # because `scope(:map)` finds scopes in this slice only.
      #
      # Render it with `scope(:map, pins:).render("shared/map")`, where each pin is a hash with
      # `lat`, `lng`, `label`, and an optional `url` (see `Parts::Cafe#map_pin`).
      class Map < Admin::Views::Scope
        # Props for the `map` front-end view, as JSON. The template puts this in an HTML attribute
        # with `<%= %>`, so it is escaped once, as the attribute needs.
        def props
          JSON.generate({tiles: _context.map_tiles, pins:})
        end
      end
    end
  end
end
