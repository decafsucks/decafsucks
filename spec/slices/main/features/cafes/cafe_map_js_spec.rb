# frozen_string_literal: true

RSpec.describe "Cafes / Map on the cafe page", :web, :db, :js do
  it "draws the cafe's pin, with a popup that names the cafe as text" do
    cafe = factory[:cafe, name: %(Joe's <b>Beans</b>), lat: -37.8136, lng: 144.9631]

    visit "/cafes/#{cafe.id}"

    within("[data-defo-map]") do
      expect(page).to have_css(".leaflet-marker-icon", count: 1)

      find(".leaflet-marker-icon").click

      expect(page).to have_css(".leaflet-popup-content a[href='/cafes/#{cafe.id}']", exact_text: %(Joe's <b>Beans</b>))
      expect(page).to have_no_css(".leaflet-popup-content b")
    end
  end
end
