# frozen_string_literal: true

module Main
  module Views
    module Notes
      class Index < Main::View
        include Deps["repos.entry_repo"]

        decorate :notes, as: :entry_page do |number:|
          entry_repo.latest_noted(page: number)
        end
      end
    end
  end
end
