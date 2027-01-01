# frozen_string_literal: true

module Admin
  module Views
    module Cafes
      class Show < Admin::View
        include Deps["repos.cafe_repo", "repos.entry_repo"]

        decorate :cafe do |id:|
          cafe_repo.get(id)
        end

        # All of the cafe's entries, with or without a note.
        decorate :entries do |id:|
          entry_repo.for_cafe(id)
        end
      end
    end
  end
end
