# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      module Merge
        # Asks the admin to confirm that they want to merge a cafe into the cafe in the
        # `into_cafe_id` param. The page's form goes to {Create}.
        class New < Admin::Action
          params do
            required(:cafe_id).filled(:integer)
            required(:into_cafe_id).filled(:integer)
          end

          def handle(request, response)
            halt_error(400, response:) unless request.params.valid?

            request.params => {cafe_id:, into_cafe_id:}

            # A cafe cannot be merged into itself.
            halt_error(400, response:) if cafe_id == into_cafe_id

            response.render(view, cafe_id:, into_cafe_id:)
          end
        end
      end
    end
  end
end
