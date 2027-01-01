# frozen_string_literal: true

require "hanami/db/relation"

module Decafsucks
  module DB
    class Relation < Hanami::DB::Relation
      include Timestamps

      # Restricts to the rows where the column contains the text, in any case.
      def where_contains(column, text)
        where(Sequel.ilike(column, "%#{dataset.escape_like(text)}%"))
      end
    end
  end
end
