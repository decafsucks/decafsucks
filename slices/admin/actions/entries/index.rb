# frozen_string_literal: true

module Admin
  module Actions
    module Entries
      # Lists the entries in pages, newest first. With a `search` param, it lists only the entries
      # whose note contains that text.
      class Index < Admin::Action
        params do
          optional(:page).filled(:integer, gt?: 0)
          optional(:search).maybe(:string)
        end

        def handle(request, response)
          halt_error(400, response:) unless request.params.valid?

          search = request.params[:search]&.strip
          search = nil if search&.empty?

          response.render(view, number: request.params[:page] || 1, search:)
        end
      end
    end
  end
end
