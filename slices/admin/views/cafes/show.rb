# frozen_string_literal: true

module Admin
  module Views
    module Cafes
      class Show < Admin::View
        include Deps[
          "repos.cafe_repo",
          "repos.entry_repo",
          find_duplicates: "core.cafes.find_duplicates"
        ]

        decorate :cafe do |id:|
          cafe_repo.get(id)
        end

        # The other cafes that may be the same cafe, nearest first.
        decorate :duplicates, as: :cafe do |id:|
          find_duplicates.call(cafe_id: id)
        end

        # The other open cafe that has a similar name at the same point, after a reopen that failed
        # for that reason. Nil otherwise.
        decorate :reopen_duplicate, as: :cafe, default: nil

        # All of the cafe's entries, with or without a note.
        decorate :entries do |id:|
          entry_repo.for_cafe(id)
        end
      end
    end
  end
end
