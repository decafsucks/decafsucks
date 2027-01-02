# auto_register: false
# frozen_string_literal: true

require "text"

module Core
  module Cafes
    # Phonetic key for matching cafe names across spelling variations. All reads and writes of
    # the key must agree on the calculation.
    module Dmetaphone
      module_function

      def of(name)
        Text::Metaphone.double_metaphone(name).first
      end
    end
  end
end
