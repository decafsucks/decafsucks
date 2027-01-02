# frozen_string_literal: true

require "hanami/db/repo"

module Decafsucks
  module DB
    class Repo < Hanami::DB::Repo
      include Timestamps
    end
  end
end
