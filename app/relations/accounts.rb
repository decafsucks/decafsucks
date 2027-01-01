# frozen_string_literal: true

module Decafsucks
  module Relations
    class Accounts < Decafsucks::DB::Relation
      schema :accounts, infer: true do
        associations do
          has_one :user
        end
      end
    end
  end
end
