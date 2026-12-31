# frozen_string_literal: true

module Decafsucks
  module Relations
    class Reckons < Decafsucks::DB::Relation
      schema :reckons, infer: true do
        # A plain text column in the database. This type holds its allowed values.
        attribute :value, Decafsucks::Types::ReckonValue

        associations do
          belongs_to :user
          belongs_to :cafe
        end
      end

      # Restricts to reckons that recommend the cafe.
      def recommending
        where(value: "recommend")
      end

      # Restricts to reckons that say to avoid the cafe.
      def avoiding
        where(value: "avoid")
      end
    end
  end
end
