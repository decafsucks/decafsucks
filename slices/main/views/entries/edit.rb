# frozen_string_literal: true

module Main
  module Views
    module Entries
      class Edit < Main::View
        include Deps["repos.entry_repo", "repos.reckon_repo"]

        # Only the author gets the form. For anyone else the lookup raises, which gives a 404 page.
        decorate :entry do |id:, context:|
          entry_repo.get_authored(id, context.current_user.id)
        end

        # The entry's own fields, and the reckon that the author has on its cafe now.
        expose :values do |entry|
          reckon = reckon_repo.value_for(user_id: entry.user_id, cafe_id: entry.cafe_id)

          {visited_on: entry.visited_on, note: entry.note, reckon:}
        end

        decorate :errors, default: {}
      end
    end
  end
end
