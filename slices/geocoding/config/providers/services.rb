# frozen_string_literal: true

Geocoding::Slice.register_provider :services, namespace: true do
  start do
    settings = slice["settings"]

    location_iq = Geocoding::Services::LocationIQ.new(
      api_key: settings.location_iq_api_key,
      user_agent: settings.geocoding_user_agent
    )
    register "location_iq", location_iq
  end
end
