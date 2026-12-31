# frozen_string_literal: true

module Decafsucks
  class Settings < Hanami::Settings
    setting :session_secret, constructor: Types::String.constrained(filled: true)
  end
end
