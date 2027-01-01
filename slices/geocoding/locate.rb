# frozen_string_literal: true

module Geocoding
  # Finds where a place is, and what is at a point. It decides which of the geocoder's results to
  # use.
  #
  # This is the primary interface to geocoding from across the app, and the only exported component
  # from the Geocoding slice (see `config/slice.rb`).
  class Locate
    include Deps[geocoder: "search"]
    include Dry::Monads[:result]

    # Finds the best match for a query. The query is free text: a full street address, a street, a
    # suburb or town, or a named place.
    #
    # With a `name` (such as a cafe's name), a match that is not exact gets one more chance: the
    # geocoder looks up "name, query", and its first exact result inside the first match's bounds
    # wins. People know "Seven Seeds, in Carlton" better than a street address, and the geocoder may
    # know the cafe. When that lookup finds nothing suitable, or fails, the first match stays.
    #
    # @return [Success<Result>] if a place matches, the best match
    # @return [Failure] if no place matches, with `:not_found`
    # @return [Failure] if no service can give an answer, with `:unavailable`
    def call(query, name: nil)
      geocoder.search(query).bind { |results|
        # The services list their results best first.
        place = results.first

        if place.nil?
          Failure[:not_found]
        elsif place.exact? || name.to_s.strip.empty?
          Success(place)
        else
          Success(named_place(name, query, inside: place) || place)
        end
      }
    end

    # Finds what is at a point.
    #
    # @return [Success<Result>] if there is a place at the point, the first one
    # @return [Failure] if there is no place at the point, with `:not_found`
    # @return [Failure] if no service can give an answer, with `:unavailable`
    def at(lat, lng)
      geocoder.reverse(lat, lng).bind { |results|
        results.empty? ? Failure[:not_found] : Success(results.first)
      }
    end

    private

    def named_place(name, query, inside:)
      return unless inside.bounds

      geocoder.search("#{name}, #{query}").value_or([]).find { |result|
        result.exact? && inside.bounds.include?(result.lat, result.lng)
      }
    end
  end
end
