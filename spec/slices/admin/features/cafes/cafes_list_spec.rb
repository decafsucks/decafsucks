# frozen_string_literal: true

RSpec.describe "Admin / Cafes list", :web, :db do
  before { sign_in(admin: true) }

  def rows = all(:test_id, "cafe-row").map { _1.all("td").map(&:text) }

  specify "The list shows the cafes, newest first" do
    older = factory[:cafe, name: "Seven Seeds", address: "114 Berkeley St", created_at: Time.now - 60]
    newer = factory[:cafe, name: "Proud Mary", address: "172 Oxford St", closed_at: Time.new(2026, 3, 2, 9)]
    2.times { factory[:entry, cafe_id: older.id] }
    factory[:entry, cafe_id: older.id, note: nil]
    factory[:entry, cafe_id: newer.id]
    factory[:cafe, name: "Market Lane", address: "Queen Victoria Market"]

    visit "/admin/cafes"

    expect(page).to have_title("Cafes · Decaf Sucks Admin")
    expect(rows).to eq [
      ["Market Lane", "Queen Victoria Market", "No entries", "Open"],
      ["Proud Mary", "172 Oxford St", "1 entry", "Closed 2 March 2026"],
      ["Seven Seeds", "114 Berkeley St", "3 entries", "Open"]
    ]
    expect(page).to have_link("Seven Seeds", href: "/admin/cafes/#{older.id}")
  end

  specify "The search matches part of a name, and treats % and _ as plain text" do
    factory[:cafe, name: "Seven Seeds"]
    factory[:cafe, name: "Brother Baba Budan"]
    factory[:cafe, name: "100% Arabica"]
    factory[:cafe, name: "1000 Arabica"]
    factory[:cafe, name: "Cafe_One"]
    factory[:cafe, name: "Cafe One"]

    visit "/admin/cafes"
    fill_in "Name contains", with: "SEEDS"
    click_on "Search"

    expect(page).to have_current_path("/admin/cafes?search=SEEDS")
    expect(rows.map(&:first)).to eq ["Seven Seeds"]
    expect(page).to have_field("Name contains", with: "SEEDS")

    visit "/admin/cafes?search=100%25"
    expect(rows.map(&:first)).to eq ["100% Arabica"]

    visit "/admin/cafes?search=e_o"
    expect(rows.map(&:first)).to eq ["Cafe_One"]

    visit "/admin/cafes?search=nothing+like+it"
    expect(page).to have_content("No cafe names contain “nothing like it”.")
  end

  specify "The page links keep the search" do
    stub_const("Admin::Repos::CafeRepo::PER_PAGE", 2)
    3.times { |i| factory[:cafe, name: "Cafe #{i + 1}", created_at: Time.now - (3 - i)] }
    factory[:cafe, name: "Other", created_at: Time.now - 100]

    visit "/admin/cafes?search=cafe"

    expect(rows.map(&:first)).to eq ["Cafe 3", "Cafe 2"]
    expect(page).to have_no_link("Newer cafes")

    click_on "Older cafes"

    expect(page).to have_current_path("/admin/cafes?search=cafe&page=2")
    expect(rows.map(&:first)).to eq ["Cafe 1"]
    expect(page).to have_no_link("Older cafes")

    click_on "Newer cafes"

    expect(page).to have_current_path("/admin/cafes?search=cafe")
  end

  specify "A page past the end is empty, and a page that is not a number is a bad request" do
    factory[:cafe]

    visit "/admin/cafes?page=2"
    expect(page).to have_content("There are no cafes on this page.")

    visit "/admin/cafes?page=nope"
    expect(page.status_code).to eq 400
    expect(page).to have_content("Bad request")
    expect(page).to have_css(".site-header-admin")
  end
end
