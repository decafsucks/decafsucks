# auto_register: false
# frozen_string_literal: true

module Main
  # The base class for each action in this slice.
  class Action < Decafsucks::Action
    include Deps[
      bad_request_view: "views.errors.bad_request",
      not_found_view: "views.errors.not_found"
    ]

    include Decafsucks::Actions::ErrorPages
  end
end
