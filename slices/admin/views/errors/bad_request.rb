# frozen_string_literal: true

module Admin
  module Views
    module Errors
      # The 400 page in the admin layout. An admin sees it for a request that is not valid, such as
      # a page number that is not a number (see `Decafsucks::Actions::ErrorPages`).
      class BadRequest < Admin::View
      end
    end
  end
end
