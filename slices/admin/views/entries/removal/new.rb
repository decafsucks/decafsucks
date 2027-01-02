# frozen_string_literal: true

module Admin
  module Views
    module Entries
      module Removal
        class New < Admin::View
          # The entry to remove, with its author and its cafe.
          decorate :entry
        end
      end
    end
  end
end
