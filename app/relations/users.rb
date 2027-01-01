# frozen_string_literal: true

module Decafsucks
  module Relations
    class Users < Decafsucks::DB::Relation
      schema :users, infer: true do
        associations do
          belongs_to :account
        end
      end
    end
  end
end
