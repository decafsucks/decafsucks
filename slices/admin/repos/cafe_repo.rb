# frozen_string_literal: true

module Admin
  module Repos
    class CafeRepo < Admin::DB::Repo
      # The number of cafes on one page of `#latest`.
      PER_PAGE = 50

      # Returns the cafe.
      #
      # @return [Admin::Structs::Cafe]
      # @raise [ROM::TupleCountMismatchError] for an unknown cafe
      def get(id)
        cafes.by_pk(id).one!
      end

      # Returns the cafe, with its `entry_count`.
      #
      # @return [Admin::Structs::Cafe]
      # @raise [ROM::TupleCountMismatchError] for an unknown cafe
      def get_with_entry_count(id)
        with_entry_count(cafes.by_pk(id)).one!
      end

      # Returns one page of cafes, newest first. Each cafe has an `entry_count`. With
      # `name_contains`, it returns only the cafes whose name contains that text, in any case.
      #
      # @return [Decafsucks::DB::Page<Admin::Structs::Cafe>]
      def latest(name_contains: nil, page: 1, per_page: PER_PAGE)
        relation = name_contains ? cafes.where_contains(:name, name_contains) : cafes

        Decafsucks::DB::Page.from(
          with_entry_count(relation)
            .order { [created_at.desc, id.desc] }
            .per_page(per_page)
            .page(page)
        )
      end

      private

      # Adds an `entry_count` to each cafe, as a subquery column, so it needs no query per cafe.
      def with_entry_count(relation)
        relation.select_append(
          entries
            .where(entries[:cafe_id].qualified.is(cafes[:id].qualified))
            .unordered
            .select { integer.count(id).as(:entry_count) }
            .query
            .as(:entry_count)
        )
      end
    end
  end
end
