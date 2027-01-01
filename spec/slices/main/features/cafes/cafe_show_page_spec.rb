# frozen_string_literal: true

require "json"

RSpec.describe "Cafes / Show page", :web, :db do
  specify "Visiting the cafe show page" do
    cafe = factory[:cafe, name: "Group Seven", address: "1 Smith St", lat: -37.8136, lng: 144.9631]

    visit "/cafes/#{cafe.id}"

    expect(page).to have_title("Group Seven · Decaf Sucks")
    expect(page).to have_css("head meta[property='og:title'][content='Group Seven']", visible: false)
    expect(page).to have_css("head meta[property='og:description'][content='1 Smith St. No notes yet.']", visible: false)
    expect(page).to have_css("h1", text: "Group Seven")
    expect(page).to have_content("1 Smith St")
    expect(page).to have_link("Log this cafe", href: "/cafes/#{cafe.id}/entries/new")
    expect(page).to have_link("Open in a map", href: "https://www.openstreetmap.org/?mlat=-37.8136&mlon=144.9631#map=18/-37.8136/144.9631")
  end

  specify "Entries with notes show their author, date, and reckon, newest first" do
    cafe = factory[:cafe]
    jane = factory[:user, name: "Jane Bean"]
    sam = factory[:user, name: "Sam Crema"]
    factory[:entry, cafe_id: cafe.id, user_id: jane.id, note: "Older visit", visited_on: Date.new(2024, 1, 15)]
    factory[:entry, cafe_id: cafe.id, user_id: sam.id, note: "Undated", visited_on: nil, created_at: Time.new(2024, 3, 3, 9)]
    factory[:reckon, cafe_id: cafe.id, user_id: jane.id, value: "recommend"]

    visit "/cafes/#{cafe.id}"

    entries = all(:test_id, "note")
    expect(entries.map { _1.find(:test_id, "note-text").text }).to eq ["Undated", "Older visit"]
    expect(entries[1]).to have_content("By Jane Bean · Visited 15 January 2024 · 👍 Recommend")
    expect(entries[1]).to have_css("time[datetime='2024-01-15']")
    expect(entries[0]).to have_content("By Sam Crema · Logged 3 March 2024")
    expect(entries[0]).to have_no_content("Recommend")
  end

  specify "Entries with no note are not listed, and their authors share one line" do
    cafe = factory[:cafe]
    noted = factory[:entry, cafe_id: cafe.id, note: "The one note"]
    # This author has a note, so the line does not name them.
    factory[:entry, cafe_id: cafe.id, user_id: noted.user_id, note: nil]
    factory[:entry, note: nil]
    %w[Ed Di Cy Bo Ada].each do |name|
      user = factory[:user, name:]
      2.times { factory[:entry, cafe_id: cafe.id, user_id: user.id, note: nil] }
    end

    visit "/cafes/#{cafe.id}"

    expect(all(:test_id, "note").length).to eq 1
    expect(page).to have_content("Also logged by Ada, Bo, Cy, and 2 more.")
  end

  specify "A cafe with entries but no notes says so" do
    cafe = factory[:cafe]
    factory[:entry, cafe_id: cafe.id, user_id: factory[:user, name: "Ada"].id, note: nil]

    visit "/cafes/#{cafe.id}"

    expect(page).to have_content("No notes yet.")
    expect(page).to have_content("Logged by Ada.")
  end

  specify "The page shows how many notes the cafe has, and how many people recommend it or say to avoid it" do
    cafe = factory[:cafe]
    2.times { factory[:entry, cafe_id: cafe.id] }
    factory[:entry, cafe_id: cafe.id, note: nil]
    3.times { factory[:reckon, cafe_id: cafe.id, value: "recommend"] }
    factory[:reckon, cafe_id: cafe.id, value: "avoid"]

    visit "/cafes/#{cafe.id}"

    expect(all(:test_id, "cafe-total").map(&:text))
      .to eq ["2 notes", "3 recommend", "1 avoid"]
  end

  specify "A closed cafe is marked as closed and does not offer to log it" do
    cafe = factory[:cafe, closed_at: Time.now]

    visit "/cafes/#{cafe.id}"

    expect(page).to have_content("This cafe has closed.")
    expect(page).to have_no_link("Log this cafe", href: "/cafes/#{cafe.id}/entries/new")
  end

  specify "A cafe name with quotes and HTML reaches the map intact" do
    name = %(Joe's "Best" <b>Beans</b>)
    cafe = factory[:cafe, name:, lat: -37.8136, lng: 144.9631]

    visit "/cafes/#{cafe.id}"

    map_props = JSON.parse(find("[data-defo-map]")["data-defo-map"])
    expect(map_props["pins"]).to eq [
      {"lat" => -37.8136, "lng" => 144.9631, "label" => name, "url" => "/cafes/#{cafe.id}"}
    ]
  end

  specify "The map gets its tiles from OpenStreetMap, with its credit" do
    cafe = factory[:cafe]

    visit "/cafes/#{cafe.id}"

    map_props = JSON.parse(find("[data-defo-map]")["data-defo-map"])
    expect(map_props["tiles"]).to include(
      "url" => "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
      "attribution" => a_string_including("OpenStreetMap")
    )
  end

  specify "An admin sees a link to edit the cafe" do
    cafe = factory[:cafe]
    sign_in(admin: true)

    visit "/cafes/#{cafe.id}"

    expect(page).to have_link("Edit in admin", href: "/admin/cafes/#{cafe.id}/edit")
  end

  specify "Other people do not see the link to edit the cafe" do
    cafe = factory[:cafe]

    visit "/cafes/#{cafe.id}"
    expect(page).to have_no_link("Edit in admin")

    sign_in
    visit "/cafes/#{cafe.id}"
    expect(page).to have_no_link("Edit in admin")
  end

  specify "Visiting an unknown cafe gives a 404 page" do
    visit "/cafes/0"

    expect(page.status_code).to eq 404
    expect(page).to have_content("Page not found")
  end
end
