# frozen_string_literal: true

require "bcrypt"

module Test
  module Web
    module Helpers
      SIGN_IN_PASSWORD = "password123"

      # Creates a verified account, and signs in with it through the sign-in form. Returns the
      # account's user. It waits for the signed-in page, so that a browser spec can go on at once.
      #
      # Pass `admin: true` to make the user an admin.
      def sign_in(email: "jane@example.com", admin: false)
        account = factory[
          :account,
          :verified,
          email:,
          password_hash: BCrypt::Password.create(SIGN_IN_PASSWORD)
        ]
        users = Main::Slice["relations.users"].where(account_id: account.id)
        users.update(admin: true) if admin

        visit "/sign-in"
        fill_in "Email", with: email
        fill_in "Password", with: SIGN_IN_PASSWORD
        within("main") { click_on "Sign in" }
        expect(page).to have_no_current_path("/sign-in")

        users.one
      end

      # Opens the account menu in the site header. Its links are hidden until it is open.
      def open_account_menu
        find(".account-menu summary").click
      end
    end
  end
end
