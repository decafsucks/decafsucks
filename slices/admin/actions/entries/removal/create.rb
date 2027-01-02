# frozen_string_literal: true

module Admin
  module Actions
    module Entries
      module Removal
        # Removes an entry, after the admin confirms it on the {New} page. The admin then goes to the
        # entries list.
        class Create < Admin::Action
          include Deps[
            "repos.entry_repo",
            remove_entry: "core.entries.operations.remove"
          ]

          def handle(request, response)
            request.params => {entry_id:}

            # Read the entry first, so the notice can include its details.
            entry = entry_repo.get(entry_id)
            remove_entry.call(entry_id: entry.id).value!

            response.flash[:notice] = "Removed #{entry.user.name}’s entry for #{entry.cafe.name}."
            response.redirect_to(routes.path(:admin_entries))
          end
        end
      end
    end
  end
end
