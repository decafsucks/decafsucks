# frozen_string_literal: true

module Admin
  module Repos
    class EntryRepo < Admin::DB::Repo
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
