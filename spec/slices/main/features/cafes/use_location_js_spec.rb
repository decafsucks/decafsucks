# frozen_string_literal: true

RSpec.describe "Cafes / Use my location in a browser", :web, :db, :js do
  it "searches near the browser's location" do
    factory[:cafe, name: "Seven Seeds", lat: -37.8017, lng: 144.9627]

    visit "/cafes"
    allow_location(-37.8, 144.967)

    within("form[role=search]") { click_on "Use my location" }

    expect(page).to have_current_path("/cafes?near=&lat=-37.80000&lng=144.96700")
    expect(page).to have_css("h2", text: "Cafes near this location")
    expect(page).to have_link("Seven Seeds")
  end

  it "says so when the person does not allow it" do
    visit "/cafes"

    within("form[role=search]") do
      click_on "Use my location"

      expect(page).to have_css("[role=status]", text: "You did not allow this site to use your location")
      expect(page).to have_button("Use my location", disabled: false)
    end
    expect(page).to have_current_path("/cafes")
  end
end
