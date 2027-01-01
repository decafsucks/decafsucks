# frozen_string_literal: true

module Main
  module Views
    module Home
      class Show < Main::View
        include Deps["repos.entry_repo"]

        # The number of recent notes that the home page shows.
        PER_PAGE = 10

        decorate :notes, as: Parts::Page.of(:entry) do
          entry_repo.latest_noted(per_page: PER_PAGE)
        end
      end
    end
  end
end
