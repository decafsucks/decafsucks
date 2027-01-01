# frozen_string_literal: true

module Geocoding
  class Slice < Hanami::Slice
    # `locate` is our only public component.
    export ["locate"]
  end
end
