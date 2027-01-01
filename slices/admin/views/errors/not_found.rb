# frozen_string_literal: true

module Admin
  module Views
    module Errors
      # The 404 page in the admin layout. An admin sees it for something that does not exist, such
      # as an unknown cafe (see `Decafsucks::Actions::ErrorPages`).
      class NotFound < Admin::View
      end
    end
  end
end
