# frozen_string_literal: true

module Main
  module Actions
    module Notes
      class Index < Main::Action
        params do
          optional(:page).filled(:integer, gt?: 0)
        end

        def handle(request, response)
          return handle_not_found(request, response, nil) unless request.params.valid?

          response.render(view, number: request.params[:page] || 1)
        end
      end
    end
  end
end
