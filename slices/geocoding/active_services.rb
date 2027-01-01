# frozen_string_literal: true

module Geocoding
  # The services that `Search` uses, in the order it tries them.
  #
  # To add a service, register its adapter in `config/providers/services.rb`, then inject it here
  # and put it in the list.
  class ActiveServices
    include Deps["services.location_iq"]
    include Enumerable

    def each(&) = [location_iq].each(&)
  end
end
