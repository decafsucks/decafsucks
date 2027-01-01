# frozen_string_literal: true

module Main
  module Views
    module Entries
      # The location panel for a new cafe: an HTML fragment, with no layout, that the entry form's
      # script puts into the page. See `Actions::Entries::Location`.
      class Location < Main::View
        config.layout = false

        include Deps["repos.reckon_repo", "core.cafes.find_matches"]

        # Why there is no location to show (`:not_found`, `:unavailable`, or `:invalid`), or nil.
        expose :error, default: nil

        # The cafe's name as typed, for the similar cafes.
        expose :name, default: nil

        decorate :location, default: nil

        # Existing cafes with a similar name in the area, so the person can post to one of them.
        decorate :suggestions, as: :cafe do |location, name|
          (location && !name.to_s.strip.empty?) ? find_matches.call(name:, location:) : []
        end

        # The signed-in user's reckons on the suggested cafes, by cafe id. The form shows the person's
        # reckon on a cafe when they choose it.
        expose :reckons do |suggestions, context:|
          reckon_repo.values_for_cafes(user_id: context.current_user.id, cafe_ids: suggestions.map(&:id))
        end
      end
    end
  end
end
