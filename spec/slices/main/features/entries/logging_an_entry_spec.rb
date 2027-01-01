# frozen_string_literal: true

RSpec.describe "Entries / Logging an entry for a cafe", :web, :db do
  before { sign_in }

  it "saves an entry with a date, a reckon, and a note" do
    cafe = factory[:cafe, name: "Seven Seeds"]

    visit "/cafes/#{cafe.id}"
    within("main") { click_on "Log this cafe" }

    expect(page).to have_css("h1", text: "Log Seven Seeds")
    expect(page).to have_checked_field("Neither")

    fill_in "When did you go?", with: "2024-01-15"
    choose "👍 Recommend"
    fill_in "Note", with: "Excellent single origin pour over."
    click_on "Save entry"

    expect(page).to have_flash_message "Entry saved.", type: :notice
    expect(page).to have_content("Excellent single origin pour over.")
    expect(page).to have_content("Visited 15 January 2024 · 👍 Recommend")
    expect(all(:test_id, "cafe-total").map(&:text)).to eq ["1 note", "1 recommend"]
    expect(page).to have_content("You have logged this cafe once. Last visit: 15 January 2024.")
  end

  it "saves an entry with only a date, which the cafe page does not list, or with only a note" do
    cafe = factory[:cafe, name: "Seven Seeds"]

    visit "/cafes/#{cafe.id}/entries/new"
    fill_in "When did you go?", with: "2024-01-15"
    # A note of only spaces is no note.
    fill_in "Note", with: "   "
    click_on "Save entry"

    expect(page).to have_flash_message "Entry saved.", type: :notice
    expect(page).to have_content("No notes yet.")
    expect(page).to have_content("You have logged this cafe once.")

    within("main") { click_on "Log this cafe" }
    fill_in "Note", with: "Been meaning to write this up."
    click_on "Save entry"

    expect(page).to have_content("Been meaning to write this up.")
    expect(page).to have_content(/By .+ · Logged \d/)
    expect(page).to have_content("You have logged this cafe 2 times.")
  end

  it "starts the form with the reckon that the user has on the cafe" do
    cafe = factory[:cafe, name: "Seven Seeds"]
    user = Main::Slice["relations.users"].one
    factory[:entry, user_id: user[:id], cafe_id: cafe.id]
    factory[:reckon, user_id: user[:id], cafe_id: cafe.id, value: "avoid"]

    visit "/cafes/#{cafe.id}/entries/new"

    expect(page).to have_checked_field("👎 Avoid")
  end

  # A suggestion on the new-cafe form posts the whole form here, with its cafe fields.
  it "ignores the new-cafe fields in a post to a known cafe" do
    cafe = factory[:cafe, name: "Seven Seeds"]

    page.driver.submit :post, "/cafes/#{cafe.id}/entries", {
      cafe_name: "Seven Seed", cafe_place: "Carlton", cafe_lat: "-37.8", cafe_lng: "144.967",
      note: "Posted from a suggestion.", reckon: "recommend"
    }

    expect(page).to have_current_path("/cafes/#{cafe.id}")
    expect(page).to have_content("Posted from a suggestion.")
    expect(Main::Slice["relations.cafes"].count).to eq 1
  end

  it "refuses an entry for a closed cafe" do
    cafe = factory[:cafe, name: "Seven Seeds", closed_at: Time.now]

    visit "/cafes/#{cafe.id}/entries/new"

    expect(page).to have_content("This cafe has closed, so it cannot take new entries.")
    expect(page).to have_no_field("Note")

    page.driver.submit :post, "/cafes/#{cafe.id}/entries", {note: "Sneaking one in."}

    expect(page.status_code).to eq 403
    expect(page).to have_content("This cafe has closed")
    expect(Main::Slice["relations.entries"].count).to eq 0
  end

  it "shows the form again with an error when the entry has no date and no note" do
    cafe = factory[:cafe, name: "Seven Seeds"]

    visit "/cafes/#{cafe.id}/entries/new"
    choose "👎 Avoid"
    click_on "Save entry"

    expect(page.status_code).to eq 422
    expect(page).to have_css("h1", text: "Log Seven Seeds")
    within page.find_field("Note").ancestor(".field") do
      expect(page).to have_content("must be filled when there is no date")
    end
    expect(page).to have_checked_field("👎 Avoid")
    # The script must not put today's date back into a form that is shown again.
    expect(find("[data-defo-visit-date]")["data-defo-visit-date"]).to eq '{"defaultToday":false}'
  end
end
