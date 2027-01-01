# frozen_string_literal: true

module Core
  module Repos
    class CafeRepo < Core::DB::Repo
      class CreateChangeset < ROM::Changeset::Create
        map do |tuple|
          tuple.merge(name_dmetaphone: Core::Cafes::Dmetaphone.of(tuple[:name]))
        end
      end
    end
  end
end
