# frozen_string_literal: true

require "json"

RSpec.describe "Admin / Cafe page", :web, :db do
  # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  before { sign_in(admin: true) }

  specify "The page shows the cafe's details, actions, and map" do
    cafe = factory[:cafe, name: "Group Seven", address: "1 Smith St", lat:, lng:]
    factory[:entry, cafe_id: cafe.id]

    visit "/admin/cafes/#{cafe.id}"

    expect(page).to have_title("Group Seven · Decaf Sucks Admin")
    expect(page).to have_css("h1", text: "Group Seven")
    within("h1") { expect(find(:test_id, "cafe-state")).to have_text("Open", exact: true) }
    within(:test_id, "cafe-actions") do
      expect(all("a").map(&:text)).to eq ["Edit", "See the public page (opens in a new tab)", "Close this cafe"]
      expect(page).to have_link("Edit", href: "/admin/cafes/#{cafe.id}/edit")
      expect(page).to have_link("See the public page", href: "/cafes/#{cafe.id}", target: "_blank")
    end
    expect(find(:test_id, "cafe-address")).to have_text("1 Smith St", exact: true)
    expect(find(:test_id, "cafe-point")).to have_text("-37.8136, 144.9631", exact: true)
    map_props = JSON.parse(find("[data-defo-map]")["data-defo-map"])
    expect(map_props["pins"]).to eq [{"lat" => -37.8136, "lng" => 144.9631, "label" => "Group Seven"}]
    expect(page).to have_no_field("Name")
    expect(page).to have_no_button("Save changes")
  end

  specify "A closed cafe shows the day it closed" do
    cafe = factory[:cafe, name: "Group Seven", closed_at: Time.new(2026, 3, 2, 9)]

    visit "/admin/cafes/#{cafe.id}"

    within("h1") do
      expect(find(:test_id, "cafe-state")).to have_text("Closed 2 March 2026", exact: true)
      expect(find(:test_id, "cafe-state")["title"]).to eq "Closed 2 March 2026"
    end
  end

  specify "The page lists all the cafe's entries, newest first" do
    cafe = factory[:cafe]
    jane = factory[:user, name: "Jane Bean"]
    sam = factory[:user, name: "Sam Crema"]
    factory[:entry, cafe_id: cafe.id, user_id: jane.id, note: "Older visit", visited_on: Date.new(2024, 1, 15)]
    factory[:entry, cafe_id: cafe.id, user_id: sam.id, note: nil, visited_on: Date.new(2024, 3, 3)]
    factory[:entry, cafe_id: cafe.id, user_id: jane.id, note: "A long note. #{"Very good coffee. " * 10}", visited_on: nil, created_at: Time.new(2024, 2, 1, 9)]
    factory[:entry, note: "Another cafe"]

    visit "/admin/cafes/#{cafe.id}"

    entries = all(:test_id, "entry")
    expect(entries.map { _1.text.split.join(" ") }).to eq [
      "No note. By Sam Crema · Visited 3 March 2024 (opens in a new tab)",
      "A long note. Very good coffee. Very good coffee. Very good… By Jane Bean · Logged 1 February 2024 (opens in a new tab)",
      "Older visit By Jane Bean · Visited 15 January 2024 (opens in a new tab)"
    ]
  end

  # `spec/slices/core/cafes/find_duplicates_spec.rb` covers the duplicate rule itself.
  specify "The page lists possible duplicates" do
    cafe = factory[:cafe, name: "Seven Seeds", lat:, lng:]
    duplicate = factory[:cafe, name: "Seven Seed", address: "Nearby", lat: lat + 0.001, lng:, closed_at: Time.new(2026, 3, 2, 9)]

    visit "/admin/cafes/#{cafe.id}"

    expect(all(:test_id, "duplicate").map { _1.text.split.join(" ") }).to eq [
      "Seven Seed Nearby Closed 2 March 2026 Merge Seven Seed (Nearby) into this cafe"
    ]
    expect(page).to have_link("Seven Seed", exact: true, href: "/admin/cafes/#{duplicate.id}")
  end

  specify "A cafe with no entries says so" do
    cafe = factory[:cafe]

    visit "/admin/cafes/#{cafe.id}"

    expect(page).to have_content("No entries yet.")
  end

  specify "An unknown cafe gives the admin 404 page" do
    visit "/admin/cafes/0"

    expect(page.status_code).to eq 404
    expect(page).to have_content("Page not found")
    expect(page).to have_link("Go to the list of cafes", href: "/admin/cafes")
  end
end
