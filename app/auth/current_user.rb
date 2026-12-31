# frozen_string_literal: true

module Decafsucks
  module Auth
    # Returns the signed in user for a request, or nil.
    #
    # Actions and views in every web slice use this, so it is shared from the app to all slices (see
    # `config.shared_app_component_keys` in `config/app.rb`). It keeps the user in the Rack env, so
    # a request looks up its user once at most.
    class CurrentUser
      include Deps["repos.user_repo"]

      ENV_KEY = "decafsucks.current_user"

      def call(env)
        return env[ENV_KEY] if env.key?(ENV_KEY)

        env[ENV_KEY] = find(env["rodauth"])
      end

      private

      # Order matters here:
      # - `logged_in?` ensures a session id (`account_from_session` raises otherwise).
      # - `account_from_session` loads the account `account_id` needs, and returns nil for a
      #   since-removed account, avoiding a crash for stale sessions.
      def find(rodauth)
        return unless rodauth&.logged_in? && rodauth.account_from_session

        user_repo.find_for_account(rodauth.account_id)
      end
    end
  end
end
