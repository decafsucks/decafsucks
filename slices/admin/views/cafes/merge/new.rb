# frozen_string_literal: true

module Admin
  module Views
    module Cafes
      module Merge
        class New < Admin::View
          include Deps["repos.cafe_repo"]

          # The cafe to merge, with its `entry_count`. The merge deletes this cafe.
          decorate :cafe do |cafe_id:|
            cafe_repo.get_with_entry_count(cafe_id)
          end

          # The cafe to keep, with its `entry_count`.
          decorate :into_cafe, as: :cafe do |into_cafe_id:|
            cafe_repo.get_with_entry_count(into_cafe_id)
          end
        end
      end
    end
  end
end
