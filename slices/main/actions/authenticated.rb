# auto_register: false
# frozen_string_literal: true

module Main
  module Actions
    # Action class that requires a signed in user.
    #
    # @see Decafsucks::Actions::Authentication
    class Authenticated < Main::Action
      include Decafsucks::Actions::Authentication
    end
  end
end
