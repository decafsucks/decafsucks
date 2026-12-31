# frozen_string_literal: true

module Geocoding
  # Finds places using the geocoding services.
  #
  # Other slices do not use this directly. They use `Locate`, which takes the best match.
  #
  # It answers from the cache when it can. Otherwise it tries the services in order, and moves to
  # the next one only when a service fails (see `Services::Service`). An empty result is an answer,
  # so it does not move on for that.
  class Search
    include Deps["logger", "cache", services: "active_services"]
    include Dry::Monads[:result]

    # Finds places that match an address or place name.
    #
    # @return [Success<Array<Result>>] if a service answers, the matching places, best first.
    #   This is empty when no place matches.
    # @return [Failure] if no service can give an answer, with `:unavailable`
    def search(query)
      cache.search(query) {
        first_answer { _1.search(query) }
      }
    end

    # Finds the places at a point.
    #
    # @return [Success<Array<Result>>] if a service answers, the places at the point, best
    #   first. This is empty when there is no place there.
    # @return [Failure] if no service can give an answer, with `:unavailable`
    def reverse(lat, lng)
      cache.reverse(lat, lng) {
        first_answer { _1.reverse(lat, lng) }
      }
    end

    private

    def first_answer
      services.each do |service|
        return Success(yield(service))
      rescue Services::Error => exception
        logger.warn("Geocoding with #{service.name} failed: #{exception.message}")
      end

      logger.error("Geocoding failed with every service: #{services.map(&:name).join(", ")}")
      Failure[:unavailable]
    end
  end
end
