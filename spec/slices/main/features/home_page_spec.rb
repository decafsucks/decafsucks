# frozen_string_literal: true

RSpec.describe "Home page", :web, :db do
  specify "Visiting the home page shows recent notes with their cafe and author" do
    cafe = factory[:cafe, name: "Group Seven"]
    user = factory[:user, name: "Jane Bean"]
    factory[:entry, cafe_id: cafe.id, user_id: user.id, note: "Lovely flat white.", created_at: Time.now - 60]
    factory[:entry, cafe_id: factory[:cafe, name: "Harvest"].id, note: "Sour.", created_at: Time.now - 30]
    factory[:entry, cafe_id: factory[:cafe, name: "No note"].id, note: nil, created_at: Time.now]

    visit "/"

    expect(page).to have_title("Decaf Sucks")
    expect(page).to have_css("head meta[property='og:title'][content='Decaf Sucks']", visible: false)
    expect(page).to have_css("head meta[property='og:type'][content='website']", visible: false)

    entries = page.all(:test_id, "note")
    expect(entries.map { _1.find(:test_id, "note-cafe").text }).to eq ["Harvest", "Group Seven"]
    expect(page).not_to have_link("More recent notes")
    within(entries[1]) do
      expect(page).to have_link("Group Seven", href: "/cafes/#{cafe.id}")
      expect(page).to have_content("By Jane Bean")
      expect(page).to have_content("Lovely flat white.")
    end
  end

  specify "Searching from the home page goes to the search page", :container_stubs do
    Main::Slice.container.stub("geocoding.locate", instance_double(Geocoding::Locate, call: Failure[:not_found]))

    visit "/"
    fill_in "Place or address", with: "Fitzroy"
    click_on "Search"

    expect(page).to have_current_path("/cafes?near=Fitzroy")
    expect(page).to have_content("We could not find a place called “Fitzroy”.")
  end
end
