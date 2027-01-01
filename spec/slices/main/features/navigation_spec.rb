# frozen_string_literal: true

RSpec.describe "Navigation", :web, :db do
  specify "A visitor who is not signed in sees links to sign in and to each main page" do
    visit "/"

    within("nav") do
      expect(page).to have_link("Home", href: "/")
      expect(page).to have_link("Find a cafe", href: "/cafes")
      expect(page).to have_link("Log a cafe", href: "/entries/new")
      expect(page).to have_link("Sign in", href: "/sign-in")
      expect(page).to have_no_link("Your account")
      expect(page).to have_no_button("Sign out")
    end
  end

  specify "A signed in user has an account menu with a link to their account, and a button to sign out" do
    sign_in

    open_account_menu

    within("nav") do
      expect(page).to have_link("Your account", href: "/account")
      expect(page).to have_button("Sign out")
      expect(page).to have_no_link("Sign in")
    end
  end

  specify "An admin's account menu links to the admin area" do
    sign_in(admin: true)

    open_account_menu

    expect(page).to have_link("Admin area", href: "/admin")
  end
end
