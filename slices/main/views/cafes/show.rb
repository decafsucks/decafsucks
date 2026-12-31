# frozen_string_literal: true

module Main
  module Views
    module Cafes
      class Show < Main::View
        include Deps[
          "repos.cafe_repo",
          "repos.entry_repo",
          "repos.reckon_repo",
          "repos.user_repo"
        ]

        decorate :cafe do |id:|
          cafe_repo.get(id)
        end

        # The entries that have a note. The page lists these.
        decorate :entries do |id:|
          entry_repo.noted_for_cafe(id)
        end

        # The people whose entries here have no note. The page names them in one line.
        expose :also_logged_by do |id:|
          user_repo.logged_without_note(id)
        end

        # The signed-in user's own entries here, in short, or nil for a visitor.
        expose :history do |id:, context:|
          entry_repo.history(user_id: context.current_user.id, cafe_id: id) if context.signed_in?
        end

        # The signed-in user's reckon on the cafe, or nil.
        expose :reckon do |id:, context:|
          reckon_repo.value_for(user_id: context.current_user.id, cafe_id: id) if context.signed_in?
        end
      end
    end
  end
end
