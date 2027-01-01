# auto_register: false
# frozen_string_literal: true

module Admin
  module Views
    module Parts
      class Entry < Admin::Views::Part
        DATE_FORMAT = "%-d %B %Y"

        def note? = !note.nil?

        # The start of the note, cut at a word, for a short quote. Nil when there is no note.
        def excerpt(length = 60)
          return unless note?

          text = note.split.join(" ")
          return text if text.length <= length

          "#{text[0, length].sub(/\s+\S*\z/, "")}…"
        end

        # The entry's date for people to read: the day of the visit, or for an undated entry, the
        # day it was logged. `EntryRepo` sorts entries by the same date.
        def date = visited_on || created_at.to_date

        def date_text = date.strftime(DATE_FORMAT)

        # What the date is, to go before it: "Visited 15 January 2024", "Logged 1 February 2024".
        def date_label = visited_on ? "Visited" : "Logged"
      end
    end
  end
end
