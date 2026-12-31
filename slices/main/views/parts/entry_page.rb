# auto_register: false
# frozen_string_literal: true

module Main
  module Views
    module Parts
      # One page of entries (see `Decafsucks::DB::Page`). It is a collection of `Entry` parts.
      class EntryPage < Main::Views::Part
        include Enumerable

        decorate :items, as: :entry

        def each(&) = items.each(&)
      end
    end
  end
end
