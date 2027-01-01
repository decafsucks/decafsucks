# frozen_string_literal: true

module Main
  module Views
    module Errors
      # The 400 page in the public layout. A visitor sees it for a request that is not valid, such
      # as a page number that is not a number (see `Decafsucks::Actions::ErrorPages`).
      class BadRequest < Main::View
      end
    end
  end
end
