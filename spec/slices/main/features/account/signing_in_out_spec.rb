# frozen_string_literal: true

RSpec.describe "Account / Signing in and out", :web, :db do
  specify do
    factory[
      :account,
      :verified,
      email: "jane@example.com",
      password_hash: BCrypt::Password.create("password123")
    ]

    visit "/account"
    expect(current_path).to eq "/sign-in"
    expect(page).to have_css "h1", text: "Sign in"
    expect(page).to have_flash_message "Please sign in to continue", type: :alert

    # The message shows once only
    visit "/"
    expect(page).not_to have_flash_message "Please sign in to continue"

    visit "/sign-in"
    fill_in "Email", with: "jane@example.com"
    fill_in "Password", with: "wrong-password"
    within("main") { click_on "Sign in" }

    expect(page).to have_flash_message "There was an error signing in", type: :alert
    expect(page).to have_content "invalid password"

    fill_in "Password", with: "password123"
    within("main") { click_on "Sign in" }

    expect(page).to have_flash_message "You have been signed in", type: :notice
    expect(current_path).to eq "/account"

    # Cannot sign in again
    visit "/sign-in"
    expect(current_path).to eq "/"

    open_account_menu
    click_on "Sign out"

    expect(page).to have_flash_message "You have been signed out", type: :notice
    expect(current_path).to eq "/"
  end
end
