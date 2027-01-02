# frozen_string_literal: true

RSpec.describe "Entries / Changing and deleting an entry", :web, :db do
  let(:entries) { Main::Slice["relations.entries"] }
  let(:cafe) { factory[:cafe, name: "Seven Seeds"] }

  let!(:jane) { sign_in }

  context "with the user's own entry" do
    let!(:entry) { factory[:entry, user_id: jane[:id], cafe_id: cafe.id, note: "First go.", visited_on: Date.new(2024, 1, 15)] }

    before { factory[:reckon, user_id: jane[:id], cafe_id: cafe.id, value: "recommend"] }

    it "changes the entry and the reckon, starting from the user's own profile" do
      bare = factory[:entry, user_id: jane[:id], cafe_id: cafe.id, note: nil, visited_on: Date.new(2024, 3, 2)]

      visit "/users/#{jane[:id]}"
      # An entry with no note gets a link on its short line too.
      expect(page).to have_link("Edit your entry for Seven Seeds, 2 March 2024", href: "/entries/#{bare.id}/edit")
      click_on "Edit your entry for Seven Seeds, 15 January 2024"

      expect(page).to have_css("h1", text: "Change your entry for Seven Seeds")
      expect(page).to have_field("Note", with: "First go.")
      expect(page).to have_checked_field("👍 Recommend")
      expect(page).to have_field("When did you go?", with: "2024-01-15")

      fill_in "Note", with: "Second go. Even better."
      choose "Neither"
      click_on "Save changes"

      expect(page).to have_flash_message "Entry updated.", type: :notice
      expect(page).to have_current_path("/cafes/#{cafe.id}")
      expect(page).to have_content("Second go. Even better.")
      expect(find(:test_id, "cafe-totals")).to have_no_content("recommend")
      expect(page).to have_no_content("First go.")
    end

    it "shows the form again with errors, and keeps the input, when the change is not valid" do
      visit "/"
      click_on "Edit your entry for Seven Seeds, 15 January 2024"
      fill_in "When did you go?", with: ""
      fill_in "Note", with: ""
      choose "👎 Avoid"
      click_on "Save changes"

      expect(page.status_code).to eq 422
      within(:test_id, "note-field") { expect(page).to have_content("must be filled when there is no date") }
      expect(page).to have_checked_field("👎 Avoid")
      expect(entries.by_pk(entry.id).one[:note]).to eq "First go."
    end

    it "deletes the entry, starting from the cafe page, and the reckon with the last entry for the cafe" do
      other = factory[:entry, user_id: jane[:id], cafe_id: cafe.id, note: nil, visited_on: Date.new(2024, 3, 2)]

      visit "/cafes/#{cafe.id}"
      click_on "Edit your entry for Seven Seeds, 15 January 2024"
      click_on "Delete this entry"

      expect(page).to have_flash_message "Entry deleted.", type: :notice
      expect(page).to have_current_path("/cafes/#{cafe.id}")
      expect(page).to have_no_content("First go.")
      expect(all(:test_id, "cafe-total").map(&:text)).to eq ["No notes yet", "1 recommend"]

      visit "/entries/#{other.id}/edit"
      click_on "Delete this entry"

      expect(all(:test_id, "cafe-total").map(&:text)).to eq ["No notes yet"]
      expect(entries.count).to eq 0
    end
  end

  it "does not link to another user's entry, or find it to edit, change, or delete" do
    entry = factory[:entry, cafe_id: cafe.id, note: "Not Jane's."]

    ["/", "/cafes/#{cafe.id}", "/users/#{entry.user_id}"].each do |path|
      visit path
      expect(page).to have_content("Not Jane's.")
      expect(page).to have_no_link("Edit your entry")
    end

    visit "/entries/#{entry.id}/edit"
    expect(page.status_code).to eq 404

    page.driver.submit :patch, "/entries/#{entry.id}", {note: "Jane was here."}
    expect(page.status_code).to eq 404

    page.driver.submit :delete, "/entries/#{entry.id}", {}
    expect(page.status_code).to eq 404

    expect(entries.to_a).to contain_exactly(a_hash_including(id: entry.id, note: "Not Jane's."))
  end

  it "asks a visitor who is not signed in to sign in" do
    entry = factory[:entry, user_id: jane[:id], cafe_id: cafe.id]
    open_account_menu
    click_on "Sign out"

    visit "/entries/#{entry.id}/edit"

    expect(page).to have_current_path("/sign-in")
  end
end
