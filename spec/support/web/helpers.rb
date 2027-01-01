# frozen_string_literal: true

require "bcrypt"

module Test
  module Web
    module Helpers
      SIGN_IN_PASSWORD = "password123"

      # Creates a verified account, and signs in with it through the sign-in form. Returns the
      # account's user. It waits for the signed-in page, so that a browser spec can go on at once.
      def sign_in(email: "jane@example.com")
        account = factory[
          :account,
          :verified,
          email:,
          password_hash: BCrypt::Password.create(SIGN_IN_PASSWORD)
        ]

        visit "/sign-in"
        fill_in "Email", with: email
        fill_in "Password", with: SIGN_IN_PASSWORD
        within("main") { click_on "Sign in" }
        expect(page).to have_content("Signed in as")

        Main::Slice["relations.users"].where(account_id: account.id).one
      end
    end
  end
end
