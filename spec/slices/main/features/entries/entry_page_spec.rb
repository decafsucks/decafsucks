# frozen_string_literal: true

RSpec.describe "Entries / Entry page", :web, :db do
  let(:jane) { factory[:user, name: "Jane Bean"] }
  let(:cafe) { factory[:cafe, name: "Seven Seeds", address: "114 Berkeley St"] }

  specify "An entry's page shows its note, the author's history with the cafe, their other notes, and the cafe" do
    entry = factory[:entry, user_id: jane.id, cafe_id: cafe.id, note: "Silky flat white.", visited_on: Date.new(2025, 3, 2)]
    older = factory[:entry, user_id: jane.id, cafe_id: cafe.id, note: "Good batch brew, a little thin.", visited_on: Date.new(2025, 1, 5)]
    factory[:entry, user_id: jane.id, cafe_id: cafe.id, note: nil, visited_on: Date.new(2026, 4, 9)]
    factory[:entry, cafe_id: cafe.id, note: "Someone else's note"]
    factory[:reckon, user_id: jane.id, cafe_id: cafe.id, value: "recommend"]

    visit "/entries/#{entry.id}"

    expect(page).to have_title("Jane Bean on Seven Seeds · Decaf Sucks")
    expect(page).to have_css("head meta[property='og:title'][content='Jane Bean on Seven Seeds']", visible: false)
    expect(page).to have_css("head meta[property='og:description'][content='Silky flat white.']", visible: false)
    expect(page).to have_css("head meta[property='og:type'][content='article']", visible: false)

    expect(page).to have_css("h1", text: "Jane Bean on Seven Seeds")
    expect(page).to have_content("Visited 2 March 2025 · 👍 Recommend · 3 entries here, last visit 9 April 2026")
    expect(page).to have_content("Silky flat white.")

    within(:test_id, "other-notes") do
      expect(page).to have_link("5 January 2025", href: "/entries/#{older.id}")
      expect(page).to have_content("Good batch brew, a little thin.")
      expect(page).to have_no_content("Someone else's note")
    end

    expect(page).to have_content("114 Berkeley St")
    expect(page).to have_link("See all notes on Seven Seeds", href: "/cafes/#{cafe.id}")
  end

  specify "The history says when the entry is the only one, or the latest visit" do
    only = factory[:entry, user_id: jane.id, cafe_id: cafe.id, note: nil, visited_on: Date.new(2025, 3, 2)]

    visit "/entries/#{only.id}"

    expect(page).to have_css("head meta[property='og:description'][content='Visited 2 March 2025']", visible: false)
    expect(page).to have_content("Visited 2 March 2025 · Only entry here")
    expect(page).to have_no_content("Other notes")

    latest = factory[:entry, user_id: jane.id, cafe_id: cafe.id, visited_on: Date.new(2025, 4, 1)]

    visit "/entries/#{latest.id}"

    expect(page).to have_content("2 entries here, this is the latest visit")
  end

  specify "Entry dates link to their pages from the cafe page, and a visitor gets no edit link" do
    entry = factory[:entry, user_id: jane.id, cafe_id: cafe.id, visited_on: Date.new(2025, 3, 2)]

    visit "/cafes/#{cafe.id}"
    click_link "2 March 2025"

    expect(page).to have_current_path("/entries/#{entry.id}")
    expect(page).to have_no_link("Edit")

    visit "/entries/0"

    expect(page).to have_content("Page not found")
  end
end
