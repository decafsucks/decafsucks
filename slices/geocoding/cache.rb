# frozen_string_literal: true

module Geocoding
  # Keeps answers from the geocoding services in Postgres, so that a repeated lookup does not call a
  # service again. Entries expire after the `geocoding_cache_max_age` setting, and each new entry
  # clears out the expired ones.
  #
  # It keeps only answers, including empty ones. It never keeps a failure.
  class Cache
    include Deps["settings", "repos.cache_repo"]
    include Dry::Monads[:result]

    # Returns `Success(results)` for the query from the cache. Otherwise it yields, and keeps the
    # yielded result if it is a `Success`.
    def search(query, &) = fetch("search", normalize(query), &)

    # The same as `search`, for a point. Points within about a metre share an entry.
    def reverse(lat, lng, &) = fetch("reverse", format("%.5f,%.5f", Float(lat), Float(lng)), &)

    private

    def fetch(lookup, key)
      max_age = settings.geocoding_cache_max_age
      entry = cache_repo.find_fresh(lookup:, key:, max_age:)
      return Success(entry.results.map { load(_1) }) if entry

      yield.fmap { |results|
        cache_repo.store(lookup:, key:, results: results.map { dump(_1) }, max_age:)
        results
      }
    end

    # Makes queries that differ only in case or spacing share an entry.
    def normalize(query) = query.unicode_normalize(:nfkc).downcase.split.join(" ")

    # Writes the coordinates as plain decimal strings, so they keep their precision in JSON.
    def dump(result) = result.to_h.merge(lat: result.lat.to_s("F"), lng: result.lng.to_s("F"))

    def load(hash) = Result.new(hash.transform_keys(&:to_sym))
  end
end
