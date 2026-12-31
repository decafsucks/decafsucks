# frozen_string_literal: true

RSpec.describe "Reckons / Setting a reckon on a cafe", :web, :db do
  let(:cafe) { factory[:cafe, name: "Seven Seeds"] }

  let!(:jane) { sign_in }

  def pressed = all("button[aria-pressed=true]").map(&:text)

  context "with entries for the cafe" do
    before do
      factory[:entry, user_id: jane[:id], cafe_id: cafe.id, visited_on: Date.new(2024, 1, 15), note: nil]
      factory[:entry, user_id: jane[:id], cafe_id: cafe.id, visited_on: Date.new(2024, 3, 2), note: nil]
      factory[:entry, user_id: jane[:id], cafe_id: cafe.id, visited_on: nil, note: "From memory."]
      factory[:entry, cafe_id: cafe.id, visited_on: Date.new(2024, 4, 1), note: nil]
    end

    it "shows the user's own log for the cafe, and sets, changes, and removes their reckon" do
      visit "/cafes/#{cafe.id}"

      # The last visit is the latest date among the user's own entries.
      expect(page).to have_content("You have logged this cafe 3 times. Last visit: 2 March 2024.")
      expect(pressed).to eq ["Neither"]

      click_on "👍 Recommend"
      expect(page).to have_flash_message "Saved your reckoning.", type: :notice
      expect(pressed).to eq ["👍 Recommend"]
      expect(find(:test_id, "cafe-totals")).to have_content("1 recommend")

      click_on "👎 Avoid"
      expect(pressed).to eq ["👎 Avoid"]
      expect(find(:test_id, "cafe-totals")).to have_content("1 avoid")

      click_on "Neither"
      expect(pressed).to eq ["Neither"]
      expect(find(:test_id, "cafe-totals")).to have_no_content("avoid")
    end
  end

  context "with no entry for the cafe" do
    it "does not offer a reckon, and refuses one" do
      visit "/cafes/#{cafe.id}"
      expect(page).to have_no_button("👍 Recommend")
      expect(page).to have_no_content("You have logged this cafe")

      page.driver.submit :patch, "/cafes/#{cafe.id}/reckon", {reckon: "recommend"}

      expect(page).to have_flash_message "Log this cafe before you say what you reckon.", type: :alert
      expect(Main::Slice["relations.reckons"].count).to eq 0
    end
  end
end
