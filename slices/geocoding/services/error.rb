# auto_register: false
# frozen_string_literal: true

module Geocoding
  module Services
    # Raised by a service when it cannot give an answer: for example a network error, a timeout, or
    # an error response. A search with no matching places is not an error.
    class Error < StandardError
    end
  end
end
