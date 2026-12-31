# auto_register: false
# frozen_string_literal: true

module Main
  module Views
    module Scopes
      # A person's log: their entries, newest first.
      #
      # Render it with `scope(:log, entries:, fold: true).render("users/log")`.
      #
      # An entry with a note gets a full block. An entry with no note gets one short line. With
      # `fold: true`, entries with no note that follow each other for the same cafe share one line.
      class Log < Main::Views::Scope
        # The entries in the groups that the template shows. Each group is an array of entries. A
        # group with more than one entry is a run of entries with no note for the same cafe.
        def groups
          return entries.zip unless _locals[:fold]

          entries.chunk_while { |a, b| !a.note? && !b.note? && a.cafe_id == b.cafe_id }.to_a
        end
      end
    end
  end
end
