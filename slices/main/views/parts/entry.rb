# auto_register: false
# frozen_string_literal: true

module Main
  module Views
    module Parts
      class Entry < Main::Views::Part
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

        # @param user [Struct, nil] the signed-in user, or nil for a visitor
        def written_by?(user) = !user.nil? && user_id == user.id

        # How well the author knows the cafe, in a few words for a line of small print. Such as
        # "3 entries here, last visit 9 April 2026".
        #
        # @param history [Repos::EntryRepo::History] the author's entries for the cafe
        def history_text(history)
          return "Only entry here" if history.count == 1

          last_visit =
            if visited_on && visited_on == history.last_visited_on
              ", this is the latest visit"
            elsif history.last_visited_on
              ", last visit #{history.last_visited_on.strftime(DATE_FORMAT)}"
            end

          "#{history.count} entries here#{last_visit}"
        end
      end
    end
  end
end
