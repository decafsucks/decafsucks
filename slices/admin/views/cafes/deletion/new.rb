# frozen_string_literal: true

module Admin
  module Views
    module Cafes
      module Deletion
        class New < Admin::View
          # The cafe to delete, with its `entry_count`.
          decorate :cafe
        end
      end
    end
  end
end
