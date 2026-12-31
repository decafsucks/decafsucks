# frozen_string_literal: true

module Geocoding
  # Settings for the geocoding slice.
  class Settings < Hanami::Settings
    # Sent to every service. Public services ask for a User-Agent that names the app.
    setting :geocoding_user_agent,
      default: "Decaf Sucks (https://decafsucks.com)",
      constructor: Types::String.constrained(filled: true)

    # Seconds to keep an answer in the cache. The default is 30 days.
    setting :geocoding_cache_max_age,
      default: 30 * 24 * 60 * 60,
      constructor: Types::Params::Integer.constrained(gteq: 0)

    setting :location_iq_api_key, constructor: Types::String.constrained(filled: true)
  end
end
