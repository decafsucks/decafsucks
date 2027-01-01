# frozen_string_literal: true

# The date on the entry form, in a browser: it starts as today, and has "Today" and "Undated"
# buttons.
RSpec.describe "Entries / Date in a browser", :web, :db, :js do
  let(:cafe) { factory[:cafe, name: "Seven Seeds"] }

  before { sign_in }

  it "starts as today, so that an entry needs nothing more" do
    visit "/cafes/#{cafe.id}/entries/new"
    expect(page).to have_field("When did you go?", with: Date.today.iso8601)

    click_on "Save entry"

    expect(page).to have_flash_message "Entry saved.", type: :notice
    expect(page).to have_content("You have logged this cafe once. Last visit: #{Date.today.strftime("%-d %B %Y")}.")
  end

  it "stays undated when the form is shown again after a failed post" do
    visit "/cafes/#{cafe.id}/entries/new"

    click_on "Undated"
    expect(page).to have_field("When did you go?", with: "")
    expect(page).to have_button("Undated", disabled: true)
    click_on "Save entry"

    expect(page).to have_content("must be filled when there is no date")
    expect(page).to have_field("When did you go?", with: "")

    click_on "Today"
    expect(page).to have_field("When did you go?", with: Date.today.iso8601)
  end
end
