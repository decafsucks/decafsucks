# frozen_string_literal: true

module Decafsucks
  module DB
    module Commands
      # Creates a user's reckon on a cafe, or replaces the value of the one that is there. It is one
      # statement, so two requests at the same time cannot both insert.
      class UpsertReckon < ROM::SQL::Postgres::Commands::Upsert
        relation :reckons
        register_as :upsert
        result :one

        conflict_target %i[user_id cafe_id]
        update_statement(value: Sequel[:excluded][:value])
      end
    end
  end
end
