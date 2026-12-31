# auto_register: false
# frozen_string_literal: true

module Main
  class Action < Decafsucks::Action
    include Deps[not_found_view: "views.errors.not_found"]

    # Repo `get_*` methods use ROM's `one!`, which raises this when no record is found. Views and
    # `core` operations both look records up this way, so this turns a missing record into a 404
    # page for both.
    handle_exception ROM::TupleCountMismatchError => :handle_not_found

    private

    def handle_not_found(_request, response, _exception)
      response.status = 404
      response.render(not_found_view)
    end
  end
end
