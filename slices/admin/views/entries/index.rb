# frozen_string_literal: true

module Admin
  module Views
    module Entries
      class Index < Admin::View
        include Deps["repos.entry_repo"]

        # The text to find in notes, to fill the search form again. Nil for no search.
        expose :search, default: nil

        decorate :entries, as: :page do |number:, search: nil|
          entry_repo.latest(note_contains: search, page: number)
        end
      end
    end
  end
end
