# auto_register: false
# frozen_string_literal: true

require "forwardable"

module Decafsucks
  module DB
    # One page of records from a relation that uses the `pagination` plugin. It is a collection of
    # its records. Its page numbers come from the relation's pager
    # (`ROM::SQL::Plugin::Pagination::Pager`).
    Page = Data.define(:items, :pager) do
      extend Forwardable
      include Enumerable

      def_delegators :pager, :current_page, :prev_page, :next_page

      # Loads the page that the relation has selected with `page`.
      def self.from(relation) = new(items: relation.to_a, pager: relation.pager)

      def each(&) = items.each(&)
    end
  end
end
