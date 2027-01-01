# frozen_string_literal: true

module Main
  module Actions
    module Account
      class Show < Authenticated
        def handle(*, response)
          response.render(view)
        end
      end
    end
  end
end
