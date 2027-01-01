# auto_register: false
# frozen_string_literal: true

module Main
  module Views
    # Helpers for every template, part, and scope in this slice.
    module Helpers
      RECKON_TEXTS = {"recommend" => "👍 Recommend", "avoid" => "👎 Avoid", nil => "Neither"}.freeze

      # The words for a reckon, such as "👍 Recommend". Nil is the choice of neither reckon.
      def reckon_text(value) = RECKON_TEXTS.fetch(value)
    end
  end
end
