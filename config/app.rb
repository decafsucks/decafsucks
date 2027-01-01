# frozen_string_literal: true

require "hanami"

module Decafsucks
  class App < Hanami::App
    # The classic slice needs the old app's database, so it loads only for the import task (see
    # `lib/tasks/classic.rake`). Set HANAMI_SLICES to load other slices.
    config.slices = %w[admin core geocoding main] unless ENV.key?("HANAMI_SLICES")

    config.shared_app_component_keys += ["auth.current_user"]

    config.actions.sessions = :cookie, {secret: settings.session_secret}

    # Allow blob URLs for Leaflet web workers
    config.actions.content_security_policy[:script_src] += " blob:"

    config.inflections do |i|
      i.acronym "IQ"
      i.plural "cafe", "cafes"
    end
  end
end
