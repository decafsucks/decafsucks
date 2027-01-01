# frozen_string_literal: true

module Main
  module Views
    module Entries
      # The entry form. With no cafe, the form also asks for the cafe's name and where it is, and
      # `core` finds the cafe or adds it. `Cafes::Entries::New` is the same form for a known cafe.
      class New < Main::View
        expose :cafe, default: nil

        decorate :errors, default: {}

        # True when the post failed because no geocoding service could answer.
        expose :places_unavailable, default: false

        # Values for the form when it is first shown. A form shown again after a failed post takes
        # the person's own input from the request.
        expose :values, default: {}

        # True for a form that is shown for the first time, which starts with today's date. A form
        # shown again keeps the person's own date, which can be empty.
        expose :default_today, default: true
      end
    end
  end
end
