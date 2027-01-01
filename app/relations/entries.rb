# frozen_string_literal: true

module Decafsucks
  module Relations
    class Entries < Decafsucks::DB::Relation
      schema :entries, infer: true do
        associations do
          belongs_to :user
          belongs_to :cafe
        end
      end

      # Gives `per_page`, `page` and `pager`. A repo sets the page size each time.
      use :pagination

      # Restricts to the entries that a user wrote. Only its author may change an entry, so every
      # lookup of an entry to change goes through this scope.
      def authored_by(user_id)
        where(user_id:)
      end

      # Restricts to the entries that have a note. An entry with no note has a NULL note, never a
      # blank one (the table's `entries_note_not_blank` constraint holds this).
      def noted
        exclude(note: nil)
      end
    end
  end
end
