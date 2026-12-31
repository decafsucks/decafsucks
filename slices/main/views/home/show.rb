# frozen_string_literal: true

module Main
  module Views
    module Home
      class Show < Main::View
        include Deps["repos.entry_repo"]

        decorate :notes, as: :entry_page do
          entry_repo.latest_noted(per_page: 10)
        end
      end
    end
  end
end
