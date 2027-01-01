# frozen_string_literal: true

module Main
  module Views
    module Errors
      # The 404 page in the public layout. A visitor sees it for something that does not exist, such
      # as an unknown cafe (see `Decafsucks::Actions::ErrorPages`).
      class NotFound < Main::View
      end
    end
  end
end
