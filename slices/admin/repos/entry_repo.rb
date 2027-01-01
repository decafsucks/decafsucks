# frozen_string_literal: true

module Admin
  module Repos
    class EntryRepo < Admin::DB::Repo
      # The number of entries on one page of `#latest`.
      PER_PAGE = 50

      # Returns the entry, with its author and its cafe.
      #
      # @return [Admin::Structs::Entry]
      # @raise [ROM::TupleCountMismatchError] for an unknown entry
      def get(id)
        entries.by_pk(id).combine(:user, :cafe).one!
      end

      # Returns one page of entries with their authors and cafes, newest first. With `note_contains`,
      # it returns only the entries whose note contains that text.
      #
      # @return [Decafsucks::DB::Page<Admin::Structs::Entry>]
      def latest(note_contains: nil, page: 1, per_page: PER_PAGE)
        relation = note_contains ? entries.where_contains(:note, note_contains) : entries

        Decafsucks::DB::Page.from(
          relation
            .order { [created_at.desc, id.desc] }
            .per_page(per_page)
            .page(page)
            .combine(:user, :cafe)
        )
      end

      # Returns all of a cafe's entries, with or without a note, with their authors, newest first.
      #
      # @return [Array<Admin::Structs::Entry>]
      def for_cafe(cafe_id)
        newest_first(entries.where(cafe_id:))
          .combine(:user)
          .to_a
      end

      private

      def newest_first(relation)
        # An entry's date is the day of the visit. An undated entry falls back to the day it was
        # logged. The public pages sort entries by the same date.
        relation.order { [coalesce(visited_on, created_at.cast(:date)).desc, id.desc] }
      end
    end
  end
end
