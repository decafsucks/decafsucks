# auto_register: false
# frozen_string_literal: true

module Main
  module Views
    module Parts
      class Cafe < Main::Views::Part
        # Zoom level for the link to a cafe's location on OpenStreetMap: close enough to see the
        # street.
        MAPS_ZOOM = 18

        # This cafe's pin for the `map` front-end view (see `Scopes::Map`).
        def map_pin
          {**point, label: name, url: context.routes.path(:cafe, id:)}
        end

        # A link that opens this cafe's location on OpenStreetMap. On a phone this can open a maps
        # app, and it works without JavaScript.
        def maps_url
          point => {lat:, lng:}
          "https://www.openstreetmap.org/?mlat=#{lat}&mlon=#{lng}#map=#{MAPS_ZOOM}/#{lat}/#{lng}"
        end

        # The distance from a search point, such as "350 m" or "1.2 km". Only cafes from a search
        # near a point have a distance.
        def distance_text
          if distance < 1_000
            "#{(distance / 10).round * 10} m"
          else
            format("%.1f km", distance / 1_000)
          end
        end

        def closed? = !closed_at.nil?

        # What people say about the cafe, such as ["4 notes", "3 recommend", "1 avoid"]. A reckon
        # that nobody has is left out.
        def totals
          [
            note_count_text,
            ("#{recommend_count} recommend" if recommend_count.positive?),
            ("#{avoid_count} avoid" if avoid_count.positive?)
          ].compact
        end

        def note_count_text
          case note_count
          when 0 then "No notes yet"
          when 1 then "1 note"
          else "#{note_count} notes"
          end
        end

        private

        def point = {lat: lat.to_f, lng: lng.to_f}
      end
    end
  end
end
