# frozen_string_literal: true

RSpec.describe "Cafes / Unknown cafe", :web, :db do
  before { sign_in }

  it "gives a 404 page for posting an entry" do
    page.driver.submit :post, "/cafes/0/entries", {note: "Where am I?"}

    expect(page.status_code).to eq 404
    expect(page).to have_content("Page not found")
  end
end
