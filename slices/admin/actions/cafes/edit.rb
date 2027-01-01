# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      # Shows the form to edit a cafe.
      class Edit < Admin::Action
        def handle(request, response)
          request.params => {id:}
          response.render(view, id:)
        end
      end
    end
  end
end
