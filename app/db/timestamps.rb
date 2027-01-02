# auto_register: false
# frozen_string_literal: true

module Decafsucks
  module DB
    # SQL for the app's timestamps. {Repo} and {Relation} include this, so their subclasses can use
    # the constants by their short names. Other database classes can include it too.
    module Timestamps
      # The time now in UTC, by the database clock. The app stores its timestamps in UTC. Use this
      # when a write sets a timestamp, so that it matches the `created_at` defaults in
      # `config/db/migrate/`.
      NOW_UTC_SQL = Sequel.lit("(now() at time zone 'utc')")
    end
  end
end
