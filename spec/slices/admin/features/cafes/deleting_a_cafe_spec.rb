# frozen_string_literal: true

RSpec.describe "Admin / Deleting a cafe", :web, :db do
  before { sign_in(admin: true) }

  specify "An admin deletes a cafe" do
    cafe = factory[:cafe, name: "Seven Seeds", address: "114 Berkeley St"]
    # A cafe with no entries should have no reckons. The delete removes any that remain.
    factory[:reckon, cafe_id: cafe.id]

    visit "/admin/cafes/#{cafe.id}"
    within(:test_id, "cafe-actions") { click_on "Delete this cafe" }

    expect(page).to have_css("h1", text: "Delete this cafe?")
    expect(find(:test_id, "cafe-to-delete")).to have_text("Seven Seeds")

    click_button "Delete this cafe"

    expect(page).to have_current_path("/admin/cafes")
    expect(page).to have_flash_message "Deleted Seven Seeds (114 Berkeley St).", type: :notice

    visit "/cafes/#{cafe.id}"

    expect(page.status_code).to eq 404
  end

  # The cafe page has no delete link for a cafe with entries (see `cafe_page_spec.rb`).
  specify "A cafe with entries cannot be deleted" do
    cafe = factory[:cafe, name: "Seven Seeds"]
    factory[:entry, cafe_id: cafe.id]

    page.driver.submit :post, "/admin/cafes/#{cafe.id}/deletion", {}

    expect(page).to have_current_path("/admin/cafes/#{cafe.id}")
    expect(page).to have_flash_message "Seven Seeds has entries, so it cannot be deleted.", type: :alert
  end
end
