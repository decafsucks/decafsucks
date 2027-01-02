# frozen_string_literal: true

RSpec.describe "Access to the admin area", :web, :db do
  specify "A visitor signs in, then comes back to the admin area" do
    visit "/admin"

    expect(current_path).to eq "/sign-in"
    expect(page).to have_flash_message "Please sign in to continue", type: :alert

    sign_in(admin: true)

    expect(current_path).to eq "/admin/cafes"
    expect(page).to have_css "h1", text: "Cafes"
  end

  specify "An admin's account menu links to the public site" do
    sign_in(admin: true)

    visit "/admin"
    open_account_menu

    expect(page).to have_link("Public site", href: "/")
  end

  specify "A user who is not an admin gets the public 404 page" do
    sign_in

    visit "/admin"

    expect(page.status_code).to eq 404
    expect(page.response_headers["Content-Type"]).to start_with "text/html"
    expect(page.html).to eq Hanami.app.root.join("public", "404.html").read
  end
end
