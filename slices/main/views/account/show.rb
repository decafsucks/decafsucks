# frozen_string_literal: true

module Main
  module Views
    module Account
      class Show < Main::View
        expose :user do |context:|
          context.current_user
        end
      end
    end
  end
end
