# frozen_string_literal: true

RSpec.describe "Admin / Editing a cafe", :web, :db do
  # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  before { sign_in(admin: true) }

  specify "An admin changes a cafe's details" do
    cafe = factory[:cafe, name: "Seven Seeds", address: "1 Smith St", lat:, lng:]

    visit "/admin/cafes/#{cafe.id}/edit"

    expect(page).to have_title("Edit Seven Seeds · Decaf Sucks Admin")
    expect(page).to have_link("Back to Seven Seeds", href: "/admin/cafes/#{cafe.id}")
    expect(page).to have_field("Name", with: "Seven Seeds")
    expect(page).to have_field("Address", with: "1 Smith St")
    expect(page).to have_field("Latitude", with: "-37.8136")
    expect(page).to have_field("Longitude", with: "144.9631")

    fill_in "Name", with: "Seven Seeds Carlton"
    fill_in "Address", with: "114 Berkeley St, Carlton"
    fill_in "Latitude", with: "-37.80175"
    fill_in "Longitude", with: "144.96415"
    click_on "Save changes"

    expect(page).to have_current_path("/admin/cafes/#{cafe.id}")
    expect(page).to have_flash_message "Cafe updated.", type: :notice
    expect(page).to have_css("h1", text: "Seven Seeds Carlton")
    expect(find(:test_id, "cafe-address")).to have_text("114 Berkeley St, Carlton")
    expect(find(:test_id, "cafe-point")).to have_text("-37.80175, 144.96415")
  end

  specify "Invalid input shows the form again with errors" do
    cafe = factory[:cafe, name: "Seven Seeds", lat:, lng:]

    visit "/admin/cafes/#{cafe.id}/edit"
    fill_in "Name", with: " "
    fill_in "Latitude", with: "95"
    fill_in "Longitude", with: "145.1"
    click_on "Save changes"

    expect(page.status_code).to eq 422
    expect(page).to have_css("h1", text: "Edit Seven Seeds")
    within(:test_id, "name-field") { expect(page).to have_content("must be filled") }
    within(:test_id, "lat-field") { expect(page).to have_content("must be less than or equal to 90") }
    expect(page).to have_field("Latitude", with: "95")
    expect(page).to have_field("Longitude", with: "145.1")
  end

  # `spec/slices/core/cafes/operations/update_spec.rb` covers how the point is compared.
  specify "A similar name at another cafe's point offers a merge" do
    other = factory[:cafe, name: "Seven Seeds", address: "1 Smith St", lat:, lng:]
    cafe = factory[:cafe, name: "Proud Mary", address: "172 Oxford St", lat: lat + 0.01, lng:]

    visit "/admin/cafes/#{cafe.id}/edit"
    fill_in "Name", with: "Seven Seed"
    fill_in "Latitude", with: lat.to_s
    click_on "Save changes"

    expect(page.status_code).to eq 422
    expect(page).to have_css("h1", text: "Edit Proud Mary")
    expect(find(:test_id, "duplicate-error")).to have_text(
      "Another cafe (Seven Seeds) has a similar name at the same point. " \
      "Merge the two cafes."
    )
    within(:test_id, "duplicate-error") do
      expect(page).to have_link("Seven Seeds", exact: true, href: "/admin/cafes/#{other.id}")
    end
    expect(page).to have_field("Name", with: "Seven Seed")
    expect(page).to have_field("Latitude", with: "-37.8136")
    expect(page).to have_field("Address", with: "172 Oxford St")
  end
end
