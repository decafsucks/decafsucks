# auto_register: false
# frozen_string_literal: true

module Admin
  module Views
    module Parts
      class Cafe < Admin::Views::Part
        DATE_FORMAT = "%-d %B %Y"

        # This cafe's pin for the `map` front-end view (see `Scopes::Map`).
        def map_pin = {**point, label: name}

        # The name and the address, such as "Seven Seeds (114 Berkeley St)". It tells apart two
        # cafes with the same name.
        def name_with_address = "#{name} (#{address})"

        # The latitude and longitude, such as "-37.8136, 144.9631".
        def point_text = "#{lat.to_f}, #{lng.to_f}"

        def closed? = !closed_at.nil?

        # The day the cafe closed, such as "3 January 2027". The day is in UTC, as the database
        # stores it.
        def closed_on_text = closed_at.strftime(DATE_FORMAT)

        # The open or closed state in a few words, such as "Open" or "Closed 3 January 2027".
        def state_text = closed? ? "Closed #{closed_on_text}" : "Open"

        # This works only for a cafe from a query that selects an `entry_count`.
        def entry_count_text
          case entry_count
          when 0 then "No entries"
          when 1 then "1 entry"
          else "#{entry_count} entries"
          end
        end

        private

        def point = {lat: lat.to_f, lng: lng.to_f}
      end
    end
  end
end
