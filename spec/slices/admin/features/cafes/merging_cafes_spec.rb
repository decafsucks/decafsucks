# frozen_string_literal: true

# `spec/slices/core/cafes/operations/merge_spec.rb` covers how the reckons move.
RSpec.describe "Admin / Merging cafes", :web, :db do
  # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  before { sign_in(admin: true) }

  specify "An admin merges a possible duplicate into a cafe" do
    cafe = factory[:cafe, name: "Seven Seeds", address: "114 Berkeley St", lat:, lng:]
    other = factory[:cafe, name: "Seven Seed", address: "12 Smith St", lat: lat + 0.001, lng:]
    factory[:entry, cafe_id: cafe.id, note: "Smooth.", visited_on: Date.new(2024, 1, 15)]
    factory[:entry, cafe_id: other.id, note: "Too bitter.", visited_on: Date.new(2024, 3, 2)]

    visit "/admin/cafes/#{cafe.id}"
    click_on "Merge Seven Seed (12 Smith St) into this cafe"

    expect(find(:test_id, "merged-cafe")).to have_text("12 Smith St")
    expect(find(:test_id, "kept-cafe")).to have_text("114 Berkeley St")

    click_on "Merge cafes"

    expect(page).to have_current_path("/admin/cafes/#{cafe.id}")
    expect(page).to have_flash_message "Merged Seven Seed (12 Smith St) into Seven Seeds. 1 entry moved.", type: :notice
    expect(all(:test_id, "entry-note").map(&:text)).to eq ["Too bitter.", "Smooth."]
    expect(page).to have_no_css("h2", text: "Possible duplicates")

    visit "/cafes/#{other.id}"

    expect(page.status_code).to eq 404
  end

  specify "The admin can swap which cafe to keep" do
    cafe = factory[:cafe, address: "114 Berkeley St"]
    other = factory[:cafe, address: "12 Smith St"]

    visit "/admin/cafes/#{other.id}/merge/new?into_cafe_id=#{cafe.id}"
    click_on "Swap"

    expect(find(:test_id, "merged-cafe")).to have_text("114 Berkeley St")
    expect(find(:test_id, "kept-cafe")).to have_text("12 Smith St")
  end

  specify "A cafe cannot be merged into itself" do
    cafe = factory[:cafe]

    visit "/admin/cafes/#{cafe.id}/merge/new?into_cafe_id=#{cafe.id}"
    expect(page.status_code).to eq 400

    page.driver.submit :post, "/admin/cafes/#{cafe.id}/merge", {into_cafe_id: cafe.id.to_s}
    expect(page.status_code).to eq 400
  end
end
