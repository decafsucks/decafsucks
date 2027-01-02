# frozen_string_literal: true

RSpec.describe "Admin / Entries list", :web, :db do
  before { sign_in(admin: true) }

  def rows = all(:test_id, "entry-row").map { _1.all("td").take(4).map(&:text) }

  specify "The list shows the entries, newest first" do
    cafe = factory[:cafe, name: "Seven Seeds"]
    jane = factory[:user, name: "Jane Bean"]
    sam = factory[:user, name: "Sam Crema"]
    factory[:entry, cafe_id: cafe.id, user_id: jane.id, note: "Good coffee.", visited_on: Date.new(2024, 1, 15), created_at: Time.now - 120]
    factory[:entry, cafe_id: cafe.id, user_id: jane.id, note: "Second go.", visited_on: nil, created_at: Time.new(2024, 2, 1, 9)]
    factory[:entry, cafe_id: cafe.id, user_id: sam.id, note: nil, visited_on: Date.new(2024, 3, 3)]

    visit "/admin"
    click_on "Entries"

    expect(page).to have_title("Entries · Decaf Sucks Admin")
    expect(rows).to eq [
      ["Sam Crema", "Seven Seeds", "Visited 3 March 2024 (opens in a new tab)", "No note."],
      ["Jane Bean", "Seven Seeds", "Visited 15 January 2024 (opens in a new tab)", "Good coffee."],
      ["Jane Bean", "Seven Seeds", "Logged 1 February 2024 (opens in a new tab)", "Second go."]
    ]
    expect(page).to have_link("Seven Seeds", href: "/admin/cafes/#{cafe.id}")
  end

  # `cafes_list_spec.rb` shows that the search treats % and _ as plain text.
  specify "The search matches part of a note" do
    factory[:entry, note: "Best flat white in town."]
    factory[:entry, note: "Try the cold brew."]
    factory[:entry, note: nil]

    visit "/admin/entries"
    fill_in "Note contains", with: "FLAT WHITE"
    click_on "Search"

    expect(page).to have_current_path("/admin/entries?search=FLAT+WHITE")
    expect(rows.map(&:last)).to eq ["Best flat white in town."]
    expect(page).to have_field("Note contains", with: "FLAT WHITE")

    visit "/admin/entries?search=nothing+like+it"
    expect(page).to have_content("No notes contain “nothing like it”.")
  end

  specify "The page links keep the search" do
    stub_const("Admin::Repos::EntryRepo::PER_PAGE", 2)
    3.times { |i| factory[:entry, note: "Visit #{i + 1}", created_at: Time.now - (3 - i)] }
    factory[:entry, note: "Other", created_at: Time.now - 100]

    visit "/admin/entries?search=visit"
    click_on "Older entries"

    expect(page).to have_current_path("/admin/entries?search=visit&page=2")
    expect(rows.map(&:last)).to eq ["Visit 1"]
  end

  specify "A page past the end, and a bad page number" do
    factory[:entry]

    visit "/admin/entries?page=2"
    expect(page).to have_content("There are no entries on this page.")

    visit "/admin/entries?page=nope"
    expect(page.status_code).to eq 400
  end
end
