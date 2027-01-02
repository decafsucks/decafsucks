# frozen_string_literal: true

module Admin
  module Views
    module Cafes
      class Index < Admin::View
        include Deps["repos.cafe_repo"]

        # The text to find in cafe names, to fill the search form again. Nil for no search.
        expose :search, default: nil

        decorate :cafes, as: :page do |number:, search: nil|
          cafe_repo.latest(name_contains: search, page: number)
        end
      end
    end
  end
end
