# frozen_string_literal: true

module Main
  module Views
    module Cafes
      module Entries
        # The entry form for a known cafe. It is the same screen as `Views::Entries::New`, with the
        # cafe given, so it uses that view's template.
        class New < Main::Views::Entries::New
          config.template = "entries/new"

          include Deps["repos.cafe_repo", "repos.reckon_repo"]

          decorate :cafe do |cafe_id:|
            cafe_repo.get(cafe_id)
          end

          # The form starts with the reckon that the person has on the cafe now.
          expose :values do |cafe_id:, context:|
            {reckon: reckon_repo.value_for(user_id: context.current_user.id, cafe_id:)}
          end
        end
      end
    end
  end
end
