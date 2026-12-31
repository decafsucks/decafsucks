# frozen_string_literal: true

module Main
  module Views
    module Entries
      class Show < Main::View
        include Deps["repos.entry_repo", "repos.cafe_repo"]

        decorate :entry do |id:|
          entry_repo.get(id)
        end

        decorate :cafe do |entry|
          cafe_repo.get(entry.cafe_id)
        end

        # The author's entries for the cafe, in short.
        expose :history do |entry|
          entry_repo.history(user_id: entry.user_id, cafe_id: entry.cafe_id)
        end

        decorate :other_notes, as: :entry do |entry|
          entry_repo.other_noted(entry)
        end
      end
    end
  end
end
