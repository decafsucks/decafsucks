# frozen_string_literal: true

RSpec.describe "Recent notes", :web, :db do
  specify "The home page links to the notes, which go back in pages" do
    stub_const("Main::Views::Home::Show::PER_PAGE", 1)
    stub_const("Main::Repos::EntryRepo::PER_PAGE", 2)
    3.times do |i|
      factory[:entry, note: "Note #{i + 1}", created_at: Time.now - (3 - i)]
    end

    visit "/"
    expect(page.all(:test_id, "note-text").map(&:text)).to eq ["Note 3"]
    click_on "More recent notes"

    expect(page).to have_current_path("/notes")
    expect(page.all(:test_id, "note-text").map(&:text)).to eq ["Note 3", "Note 2"]
    expect(page).not_to have_link("Newer notes")

    click_on "Older notes"

    expect(page).to have_current_path("/notes?page=2")
    expect(page.all(:test_id, "note-text").map(&:text)).to eq ["Note 1"]
    expect(page).not_to have_link("Older notes")

    click_on "Newer notes"

    expect(page).to have_current_path("/notes")
  end

  specify "A page past the end is empty, and a page that is not a number is a bad request" do
    factory[:entry, note: "Only note"]

    visit "/notes?page=2"
    expect(page).to have_content("There are no notes on this page.")

    visit "/notes?page=nope"
    expect(page.status_code).to eq 400
    expect(page).to have_content("Bad request")
  end
end
