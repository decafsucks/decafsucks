# frozen_string_literal: true

RSpec.describe "Account / Signing up", :web, :db, :mail do
  specify do
    visit "/sign-up"
    expect(page).to have_css "h1", text: "Sign up"

    fill_in "Email", with: "jane@example.com"
    fill_in "Password", with: "princess-of-power"
    within("main") { click_on "Sign up" }

    expect(page).to have_css "#name_error_message", text: "must be present"

    fill_in "Name", with: "Jane"
    fill_in "Password", with: "princess-of-power"
    within("main") { click_on "Sign up" }

    expect(page).to have_flash_message "An email has been sent to you with a link to verify your account", type: :notice

    expect(last_mail).to be_delivered_to("jane@example.com").with_subject "Verify your account"

    visit extract_mail_link
    click_on "Verify account"

    expect(page).to have_flash_message "Your account has been verified", type: :notice
  end
end
