# frozen_string_literal: true

module Main
  module Views
    module Users
      class Show < Main::View
        include Deps[
          "repos.user_repo",
          "repos.entry_repo",
          "repos.cafe_repo"
        ]

        expose :user do |id:|
          user_repo.get(id)
        end

        decorate :entries do |id:|
          entry_repo.by_user(id)
        end

        decorate :recommended_cafes, as: :cafe do |id:|
          cafe_repo.recommended_by(id)
        end
      end
    end
  end
end
