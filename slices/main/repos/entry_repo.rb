# frozen_string_literal: true

module Main
  module Repos
    class EntryRepo < Main::DB::Repo
      # The number of notes on one page of `#latest_noted`.
      PER_PAGE = 20

      # A user's entries for one cafe, in short: how many there are, and the date of the last visit
      # (nil when no entry has a date).
      History = Data.define(:count, :last_visited_on)

      # Returns the entry, with its cafe, if the user wrote it. For anyone else, it raises as for an
      # unknown entry.
      #
      # @return [Main::Structs::Entry]
      def get_authored(id, user_id)
        entries.by_pk(id).authored_by(user_id).combine(:cafe).one!
      end

      # Returns the entry, with its author and the author's reckon on its cafe now. It raises
      # `ROM::TupleCountMismatchError` for an unknown entry.
      #
      # @return [Main::Structs::Entry]
      def get(id)
        with_reckon(entries.by_pk(id)).combine(:user).one!
      end

      # Returns the author's newest other entries with a note for the same cafe, at most `limit` of
      # them.
      #
      # @return [Array<Main::Structs::Entry>]
      def other_noted(entry, limit: 3)
        newest_first(entries.where(user_id: entry.user_id, cafe_id: entry.cafe_id).noted.exclude(id: entry.id))
          .limit(limit)
          .to_a
      end

      # Returns a cafe's entries that have a note, with their authors, newest first.
      #
      # @return [Array<Main::Structs::Entry>]
      def noted_for_cafe(cafe_id)
        newest_first(with_reckon(entries.where(cafe_id:).noted))
          .combine(:user)
          .to_a
      end

      # Returns all of a user's entries, with their cafes, newest first.
      #
      # @return [Array<Main::Structs::Entry>]
      def by_user(user_id)
        newest_first(with_reckon(entries.authored_by(user_id)))
          .combine(:cafe)
          .to_a
      end

      # Returns one page of the entries that have a note, with their cafe and author. The newest
      # entry comes first.
      #
      # @return [Decafsucks::DB::Page<Main::Structs::Entry>]
      def latest_noted(page: 1, per_page: PER_PAGE)
        Decafsucks::DB::Page.from(
          with_reckon(entries.noted)
            .order { [created_at.desc, id.desc] }
            .per_page(per_page)
            .page(page)
            .combine(:cafe, :user)
        )
      end

      # Returns how many entries the user has for the cafe, and the date of the last visit.
      #
      # @return [History]
      def history(user_id:, cafe_id:)
        own = entries.where(user_id:, cafe_id:)

        History.new(count: own.count, last_visited_on: own.dataset.max(:visited_on))
      end

      private

      # An entry's date is the day of the visit. An undated entry falls back to the day it was
      # logged.
      def newest_first(relation)
        relation.order { [coalesce(visited_on, created_at.cast(:date)).desc, id.desc] }
      end

      # Adds a `reckon` to each entry: the reckon that the entry's author has on its cafe now, or nil.
      # It is a subquery column, so it needs no query per entry.
      def with_reckon(relation)
        relation.select_append(
          reckons
            .where(reckons[:user_id].qualified.is(entries[:user_id].qualified))
            .where(reckons[:cafe_id].qualified.is(entries[:cafe_id].qualified))
            .unordered
            .select(:value)
            .query
            .as(:reckon)
        )
      end
    end
  end
end
