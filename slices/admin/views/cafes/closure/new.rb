# frozen_string_literal: true

module Admin
  module Views
    module Cafes
      module Closure
        class New < Admin::View
          # The open cafe to close, with its `entry_count`.
          decorate :cafe
        end
      end
    end
  end
end
