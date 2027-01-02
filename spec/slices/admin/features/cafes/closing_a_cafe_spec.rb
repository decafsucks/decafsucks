# frozen_string_literal: true

RSpec.describe "Admin / Closing and reopening a cafe", :web, :db do
  before { sign_in(admin: true) }

  specify "An admin closes a cafe" do
    cafe = factory[:cafe, name: "Seven Seeds", address: "114 Berkeley St"]

    visit "/admin/cafes/#{cafe.id}"
    click_on "Close this cafe"

    expect(page).to have_css("h1", text: "Close this cafe?")
    expect(find(:test_id, "cafe-to-close")).to have_text("Seven Seeds")

    click_button "Close this cafe"

    expect(page).to have_current_path("/admin/cafes/#{cafe.id}")
    expect(page).to have_flash_message "Cafe closed.", type: :notice
    expect(find(:test_id, "cafe-state")).to have_text("Closed #{Time.now.utc.strftime("%-d %B %Y")}", exact: true)

    visit "/cafes/#{cafe.id}"

    expect(page).to have_content("This cafe has closed.")
    expect(page).to have_no_link("Log this cafe")
  end

  specify "An admin reopens a cafe" do
    cafe = factory[:cafe, name: "Seven Seeds", closed_at: Time.new(2026, 3, 2, 9)]

    visit "/admin/cafes/#{cafe.id}"
    click_on "Reopen this cafe"

    expect(page).to have_current_path("/admin/cafes/#{cafe.id}")
    expect(page).to have_flash_message "Cafe reopened.", type: :notice
    expect(find(:test_id, "cafe-state")).to have_text("Open", exact: true)

    visit "/cafes/#{cafe.id}"

    expect(page).to have_link("Log this cafe")
  end

  specify "A cafe cannot reopen when another cafe has taken its place" do
    cafe = factory[:cafe, name: "Seven Seeds", address: "114 Berkeley St", lat: -37.8136, lng: 144.9631, closed_at: Time.new(2026, 3, 2, 9)]
    factory[:cafe, name: "Seven Seed", address: "114 Berkeley Street", lat: -37.8136, lng: 144.9631]

    visit "/admin/cafes/#{cafe.id}"
    click_on "Reopen this cafe"

    expect(page.status_code).to eq 422
    expect(find(:test_id, "cafe-state")).to have_text("Closed 2 March 2026", exact: true)
    expect(find(:test_id, "reopen-error")).to have_text(
      "This cafe cannot reopen. Another open cafe (Seven Seed) has a similar name at the same point."
    )

    within(:test_id, "reopen-error") { click_on "Merge the two cafes" }

    expect(find(:test_id, "merged-cafe")).to have_text("114 Berkeley St")
    expect(find(:test_id, "kept-cafe")).to have_text("114 Berkeley Street")
  end
end
