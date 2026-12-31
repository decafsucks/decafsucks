# frozen_string_literal: true

module Main
  module Repos
    class CafeRepo < Main::DB::Repo
      # How far from a point to look for cafes, in metres.
      NEAR_RADIUS = 5_000

      # The most cafes to return from a search near a point.
      NEAR_LIMIT = 50

      # Returns the cafe with its totals (see `#with_totals`), in one query. It raises
      # `ROM::TupleCountMismatchError` for an unknown cafe.
      #
      # @return [Main::Structs::Cafe]
      def get(id)
        with_totals(cafes.by_pk(id)).one!
      end

      # Returns the open cafes within `within` metres of a point, nearest first, and at most `limit`
      # of them. Each has its `distance` in metres and its totals (see `#with_totals`). It is one
      # query, however many cafes it finds.
      #
      # @return [Array<Main::Structs::Cafe>]
      def near(lat, lng, within: NEAR_RADIUS, limit: NEAR_LIMIT)
        with_totals(
          cafes
            .not_closed
            .near(lat, lng, within:)
            .with_distance(lat, lng)
        )
          .limit(limit)
          .to_a
      end

      # Returns the cafes that a user recommends, sorted by name.
      #
      # @return [Array<Main::Structs::Cafe>]
      def recommended_by(user_id)
        cafes
          .where(id: reckons.recommending.where(user_id:).select(:cafe_id).dataset)
          .order(:name)
          .to_a
      end

      private

      # Adds a `note_count`, `recommend_count`, and `avoid_count` to each cafe, as subquery columns,
      # so they need no query per cafe. The first counts the entries that have a note. The other
      # two count the people with each reckon on the cafe.
      def with_totals(relation)
        relation.select_append(
          count_per_cafe(entries.noted, as: :note_count),
          count_per_cafe(reckons.recommending, as: :recommend_count),
          count_per_cafe(reckons.avoiding, as: :avoid_count)
        )
      end

      # A subquery column that counts the given relation's rows for each cafe.
      def count_per_cafe(relation, as:)
        relation
          .where(relation[:cafe_id].qualified.is(cafes[:id].qualified))
          .unordered
          .select { integer.count(id).as(as) }
          .query
          .as(as)
      end
    end
  end
end
