# frozen_string_literal: true

module Main
  module Actions
    module Entries
      class Destroy < Authenticated
        include Deps[delete_entry: "core.entries.operations.delete"]

        def handle(request, response)
          request.params => {id:}

          entry = delete_entry.call(entry_id: id, user_id: actor(request).user.id).value!

          response.flash[:notice] = "Entry deleted."
          response.redirect_to(routes.path(:cafe, id: entry.cafe_id))
        end
      end
    end
  end
end
