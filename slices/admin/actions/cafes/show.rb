# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      # Shows a cafe and its entries.
      class Show < Admin::Action
        def handle(request, response)
          request.params => {id:}
          response.render(view, id:)
        end
      end
    end
  end
end
