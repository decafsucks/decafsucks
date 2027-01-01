# frozen_string_literal: true

require "bcrypt"
require "roda"
require "rodauth"
require "rodauth/hanami" # see lib/rodauth/hanami.rb

module Main
  # Provides a Roda app to be used for Rodauth-based authentication.
  #
  # This app is used as a middleware in our routes.
  #
  # @see config/routes.rb
  # @see https://rodauth.jeremyevans.net
  class AuthenticationApp < Roda
    # Start the mail provider for Rodauth's email deliveries.
    Hanami.app.start :mail

    # Activate this Roda app (which includes the Rodauth features configured below) as a middleware,
    # so we can include it in Hanami's routes.
    #
    # @see config/routes.rb
    plugin :middleware

    plugin :rodauth do
      # Enable standard Rodauth features
      enable(
        :change_login,
        :change_password,
        :change_password_notify,
        :create_account,
        :login,
        :logout,
        :remember,
        :reset_password,
        :verify_account,
        :verify_login_change
      )

      # Enable and configure our own Rodauth/Hanami integration feature
      #
      # @see lib/rodauth/hanami.rb
      enable :hanami
      hanami_view_class -> { Main::View }

      # Use our own database connection, and simplify database operation: keep the password hash
      # column directly in the accounts table, and skip using database-level functions.
      db Main::Slice["db.gateway"].connection
      account_password_hash_column :password_hash
      use_database_authentication_functions? false

      # Hash passwords at the cost that BCrypt is set to. This is BCrypt's default cost, unless
      # something changes `BCrypt::Engine.cost`. The specs set it to the lowest cost, so that they
      # run fast (see `spec/support/bcrypt.rb`). Rodauth's own default is a fixed cost, which it
      # lowers only when `RACK_ENV` is "test", and this app does not set `RACK_ENV`.
      password_hash_cost { BCrypt::Engine.cost }

      require_password_confirmation? false
      verify_account_set_password? false

      # Configure redirects for signing in and out
      login_return_to_requested_location? true
      logout_redirect "/"
      already_logged_in { redirect "/" }

      # When signing up, save a user `name` into a new `users` record and associate it with the new
      # account.
      before_create_account do
        throw_error_status(422, "name", "must be present") if param("name").empty?
      end
      after_create_account do
        db[:users].insert(
          account_id: account[:id],
          name: param("name")
        )
      end

      # Always remember logins across sessions (aka "Remember me").
      after_login do
        remember_login
      end

      # Customize routes for Rodauth screens
      change_login_route "account/change-email"
      change_password_route "account/change-password"
      create_account_route "sign-up"
      login_route "sign-in"
      logout_route "sign-out"
      remember_route nil # We remember always. Don't expose user preferences route.
      reset_password_request_route "forgot-password"
      reset_password_route "reset-password"
      verify_account_resend_route "resend-verify-account"
      verify_login_change_route "verify-email-change"

      flash_error_key :alert

      # Without this, Roda's render plugin tries to find a "views/layout.erb" in the root of this
      # app (which obviously doesn't exist) and raises an Errno::ENOENT error.
      template_opts layout: nil

      # Customize UI copy, including flash messages and emails. Say "sign in", "sign out", "sign
      # up", and "email" (not "login" or "create account"), and use sentence case over title case.
      #
      # Base
      unverified_account_message "unverified account, please verify before signing in"

      # Require login
      require_login_error_flash "Please sign in to continue"

      # Login
      login_button "Sign in"
      login_error_flash "There was an error signing in"
      login_form_footer_links_heading %(<h2 class="rodauth-login-form-footer-links-heading">Other options</h2>)
      login_label "Email"
      login_notice_flash "You have been signed in"
      login_page_title "Sign in"
      no_matching_login_message "no matching account"

      # Logout
      logout_notice_flash "You have been signed out"
      logout_button "Sign out"
      logout_page_title "Sign out"

      # Login and password requirements
      already_an_account_with_this_login_message "already an account with this email"
      login_does_not_meet_requirements_message do
        "invalid email#{", #{login_requirement_message}" if login_requirement_message}"
      end

      # Create account
      create_account_button "Sign up"
      create_account_error_flash "There was an error signing up"
      create_account_link_text "Sign up"
      create_account_page_title "Sign up"

      # Verify account
      attempt_to_create_unverified_account_error_flash "The account you tried to sign up with is currently awaiting verification"
      attempt_to_login_to_unverified_account_error_flash "The account you tried to sign in with is currently awaiting verification"
      resend_verify_account_page_title "Resend verification email"
      verify_account_button "Verify account"
      verify_account_email_subject "Verify your account"
      verify_account_email_body do
        <<~EMAIL
          Someone has signed up with this email address. If you did not sign up, please ignore this
          message. If you signed up, please go to
          #{verify_account_email_link}
          to verify your account.
        EMAIL
      end
      verify_account_page_title "Verify your account"
      verify_account_resend_button "Send verification email again"
      verify_account_resend_link_text "Resend my account verification"

      # Change login
      change_login_button "Change email"
      change_login_error_flash "There was an error changing your email"
      change_login_page_title "Change email"
      same_as_current_login_message "same as current email"

      # Verify login change
      change_login_needs_verification_notice_flash "An email has been sent to you with a link to verify your email change"
      no_matching_verify_login_change_key_error_flash "There was an error verifying your email change: invalid verification key"
      verify_login_change_button "Verify email change"
      verify_login_change_duplicate_account_error_flash "Unable to change email as there is already an account with the new email"
      verify_login_change_email_subject "Verify your new email"
      verify_login_change_email_body do
        <<~EMAIL
          Someone with an account has asked to change their email to this email address:

          Old email: #{verify_login_change_old_login}

          New email: #{verify_login_change_new_login}

          If you did not ask for this change, please ignore this message. If you asked for this
          change, please go to
          #{verify_login_change_email_link}
          to verify it.
        EMAIL
      end
      verify_login_change_error_flash "Unable to verify email change"
      verify_login_change_notice_flash "Your email change has been verified"
      verify_login_change_page_title "Verify your new email"

      # Change password
      change_password_button "Change password"
      change_password_page_title "Change password"
      new_password_label "New password"
      password_changed_email_subject "Password changed"

      # Reset password
      reset_password_button "Reset password"
      reset_password_email_subject "Reset your password"
      reset_password_page_title "Reset password"
      reset_password_request_button "Send me a reset link"
      reset_password_request_link_text "Forgot password?"
      reset_password_request_page_title "Forgot password"
    end

    route do |r|
      # Save the Rodauth instance in the Rack request environment, so we can access it from a Hanami
      # Action and require authentication from there.
      #
      # @see slices/main/actions/authenticated.rb
      env["rodauth"] = rodauth

      # Enable the routes for the Rodauth features configured above.
      r.rodauth
    end
  end
end
