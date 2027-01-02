# frozen_string_literal: true

RSpec.describe "Admin / Removing an entry", :web, :db do
  before { sign_in(admin: true) }

  def rows = all(:test_id, "entry-row").map { _1.all("td").take(4).map(&:text) }

  # `changing_an_entry_spec.rb` shows that the reckon stays while the author has another entry for
  # the cafe.
  specify "An admin removes an entry" do
    cafe = factory[:cafe, name: "Seven Seeds"]
    jane = factory[:user, name: "Jane Bean"]
    factory[:entry, cafe_id: cafe.id, user_id: jane.id, note: "Too bitter.", visited_on: Date.new(2024, 1, 15)]
    factory[:reckon, cafe_id: cafe.id, user_id: jane.id, value: "avoid"]
    factory[:entry, note: "Another entry."]

    visit "/admin/entries"
    click_on "Remove Jane Bean’s entry for Seven Seeds, 15 January 2024"

    expect(page).to have_title("Remove an entry · Decaf Sucks Admin")
    expect(page).to have_css("h1", text: "Remove this entry?")
    within(:test_id, "entry-to-remove") do
      expect(page).to have_link("Seven Seeds", href: "/admin/cafes/#{cafe.id}")
      expect(page).to have_text("By Jane Bean · Visited 15 January 2024")
      expect(page).to have_text("Too bitter.")
    end

    click_on "Remove this entry"

    expect(page).to have_current_path("/admin/entries")
    expect(page).to have_flash_message "Removed Jane Bean’s entry for Seven Seeds.", type: :notice
    expect(rows.map(&:last)).to eq ["Another entry."]

    visit "/cafes/#{cafe.id}"
    expect(all(:test_id, "cafe-total").map(&:text)).to eq ["No notes yet"]
  end
end
