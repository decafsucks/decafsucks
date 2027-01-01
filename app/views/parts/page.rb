# auto_register: false
# frozen_string_literal: true

module Decafsucks
  module Views
    module Parts
      # One page of records (see `Decafsucks::DB::Page`). It is a collection of the records' parts.
      #
      # The exposure's name gives the part for each record. For example, `decorate :cafes, as: :page`
      # gives each cafe the `Cafe` part of the slice that renders the view. When the exposure's name
      # does not match the records, use `.of` to name their part.
      #
      # Each web slice has a `Parts::Page` subclass, so that `as: :page` finds it.
      class Page < Hanami::View::Part
        include Enumerable

        class << self
          # The name of the part for each record. When it is nil, the part takes the singular of the
          # exposure's name.
          attr_reader :item_name

          # Returns a subclass that gives each record the named part.
          #
          # @example
          #   decorate :notes, as: Parts::Page.of(:entry)
          def of(item_name)
            (@subclasses_by_item_name ||= {})[item_name] ||= Class.new(self) { @item_name = item_name }
          end
        end

        def each(&) = items.each(&)

        private

        def items
          @items ||= value.items.map { |item| _rendering.part(item_name, item) }
        end

        def item_name
          self.class.item_name || _rendering.inflector.singularize(_name.to_s).to_sym
        end
      end
    end
  end
end
