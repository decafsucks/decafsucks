# frozen_string_literal: true

RSpec.describe "Recent notes", :web, :db do
  specify "The home page links to more notes, and the notes page goes back in pages of 20" do
    21.times do |i|
      factory[:entry, note: "Note #{i + 1}", created_at: Time.now - (21 - i)]
    end

    visit "/"
    expect(page.all(:test_id, "note").size).to eq 10
    click_on "More recent notes"

    expect(page).to have_current_path("/notes")
    expect(page.all(:test_id, "note-text").map(&:text).first(2)).to eq ["Note 21", "Note 20"]
    expect(page.all(:test_id, "note").size).to eq 20
    expect(page).not_to have_link("Newer notes")

    click_on "Older notes"

    expect(page).to have_current_path("/notes?page=2")
    expect(page.all(:test_id, "note-text").map(&:text)).to eq ["Note 1"]
    expect(page).not_to have_link("Older notes")

    click_on "Newer notes"

    expect(page).to have_current_path("/notes")
  end

  specify "A page past the last one says so, and a page that is not a number is not found" do
    factory[:entry, note: "Only note"]

    visit "/notes?page=2"
    expect(page).to have_content("There are no notes on this page.")

    visit "/notes?page=nope"
    expect(page.status_code).to eq 404
  end
end
