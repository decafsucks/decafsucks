# frozen_string_literal: true

RSpec.describe "Account / Change email", :web, :db, :mail do
  specify do
    factory[
      :account,
      :verified,
      email: "jane@example.com",
      password_hash: BCrypt::Password.create("password123")
    ]

    # TODO: Replace with helper to have user already signed in
    visit "/sign-in"
    fill_in "Email", with: "jane@example.com"
    fill_in "Password", with: "password123"
    within("main") { click_on "Sign in" }

    visit "/account/change-email"
    expect(page).to have_css "h1", text: "Change email"
    fill_in "Email", with: "jane-new@example.com"
    fill_in "Password", with: "password123"
    click_on "Change email"

    expect(page).to have_flash_message(
      "An email has been sent to you with a link to verify your email change",
      type: :notice
    )

    expect(last_mail).to be_delivered_to("jane-new@example.com").with_subject "Verify your new email"

    visit extract_mail_link
    click_on "Verify email change"

    expect(page).to have_flash_message "Your email change has been verified", type: :notice

    visit "/sign-out"
    within("main") { click_on "Sign out" }

    # Old email does not work
    visit "/sign-in"
    fill_in "Email", with: "jane@example.com"
    fill_in "Password", with: "password123"
    within("main") { click_on "Sign in" }
    expect(page).to have_content "no matching account"

    # New email does work
    fill_in "Email", with: "jane-new@example.com"
    fill_in "Password", with: "password123"
    within("main") { click_on "Sign in" }

    expect(page).to have_flash_message "You have been signed in", type: :notice
  end
end
