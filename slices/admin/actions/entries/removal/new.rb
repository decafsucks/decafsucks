# frozen_string_literal: true

module Admin
  module Actions
    module Entries
      module Removal
        # Asks the admin to confirm that they want to remove an entry. The page's form goes to
        # {Create}.
        class New < Admin::Action
          include Deps["repos.entry_repo"]

          def handle(request, response)
            request.params => {entry_id:}

            response.render(view, entry: entry_repo.get(entry_id))
          end
        end
      end
    end
  end
end
