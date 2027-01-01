# frozen_string_literal: true

# These specs use the form without JavaScript. See `location_panel_js_spec.rb` for the panel.
RSpec.describe "Entries / Adding a cafe by logging it", :web, :db, :container_stubs do
  let(:smith_st) do
    Geocoding::Result.new(
      provider: "location_iq",
      display_name: "123 Smith St, Fitzroy VIC 3065, Australia",
      lat: "-37.8016",
      lng: "144.9836",
      precision: "exact"
    )
  end

  let(:at_pin) do
    Geocoding::Result.new(
      provider: "location_iq", display_name: "9 Gertrude St", lat: "-37.8054", lng: "144.9817",
      street: "Gertrude Street", locality: "Fitzroy", region: "Victoria"
    )
  end

  let(:geocoder) { instance_double(Geocoding::Locate, call: Success(smith_st), at: Success(at_pin)) }

  let(:cafes) { Main::Slice["relations.cafes"] }

  before do
    Core::Slice.container.stub("geocoding.locate", geocoder)

    sign_in
  end

  # The field's own box, with its errors, inside the box around all the cafe fields.
  def write_entry(name: "Seven Seeds", place: "123 Smith St, Fitzroy", note: "Excellent single origin pour over.")
    visit "/entries/new"
    fill_in "Cafe name", with: name
    fill_in "Where is it?", with: place
    fill_in "Note", with: note
    click_on "Save entry"
  end

  it "adds a new cafe at the located address, with the entry" do
    write_entry

    expect(page).to have_flash_message "Entry saved.", type: :notice
    expect(page).to have_no_content("already on Decaf Sucks")
    expect(page).to have_css("h1", text: "Seven Seeds")
    expect(page).to have_content("Excellent single origin pour over.")
    expect(geocoder).to have_received(:call).with("123 Smith St, Fitzroy", name: "Seven Seeds")
    expect(cafes.to_a).to contain_exactly(
      a_hash_including(
        name: "Seven Seeds",
        address: "123 Smith St, Fitzroy VIC 3065, Australia",
        lat: BigDecimal("-37.8016"),
        lng: BigDecimal("144.9836")
      )
    )
  end

  it "attaches the entry to a nearby cafe with a similar name, says the cafe was already listed, and keeps the reckon there" do
    existing = factory[:cafe, name: "Seven Seeds", lat: -37.8030, lng: 144.9836]
    user = Main::Slice["relations.users"].one
    factory[:reckon, user_id: user[:id], cafe_id: existing.id, value: "avoid"]

    write_entry(name: "Seven Seed", note: "Great coffee.")

    expect(page).to have_current_path("/cafes/#{existing.id}")
    expect(page).to have_flash_message "Entry saved. Seven Seeds was already on Decaf Sucks, so we added your entry to it.", type: :notice
    expect(page).to have_content("Great coffee.")
    expect(cafes.count).to eq 1
    # The form could not show the reckon on a cafe it did not know, so "Neither" leaves it.
    expect(find(:test_id, "cafe-totals")).to have_content("1 avoid")
  end

  it "adds the cafe at a posted pin with no place text, at the address of what is there" do
    page.driver.submit :post, "/entries", {cafe_name: "Seven Seeds", cafe_place: "", cafe_lat: "-37.8054", cafe_lng: "144.9817", note: "Found it on the map."}

    expect(page).to have_content("Found it on the map.")
    expect(page).to have_content("Gertrude Street, Fitzroy, Victoria")
  end

  it "refuses half a pin" do
    page.driver.submit :post, "/entries", {cafe_name: "Seven Seeds", cafe_place: "Fitzroy", cafe_lat: "-37.8054", note: "Lost."}

    expect(page.status_code).to eq 422
    expect(page).to have_content("needs both a latitude and a longitude")
    expect(cafes.count).to eq 0
  end

  it "asks for a street address when the place is not exact enough, and keeps the input" do
    allow(geocoder).to receive(:call).and_return(Success(smith_st.new(precision: "area")))

    write_entry(place: "Fitzroy")

    expect(page.status_code).to eq 422
    within(:test_id, "cafe-place-field") { expect(page).to have_content("Add its street address") }
    expect(page).to have_field("Cafe name", with: "Seven Seeds")
    expect(page).to have_field("Where is it?", with: "Fitzroy")
    expect(page).to have_field("Note", with: "Excellent single origin pour over.")
    expect(cafes.count).to eq 0
  end

  it "keeps the pin after a failed post" do
    page.driver.submit :post, "/entries", {cafe_name: "Seven Seeds", cafe_place: "Fitzroy", cafe_lat: "-37.8054", cafe_lng: "144.9817", note: ""}

    expect(page.status_code).to eq 422
    expect(page).to have_field("cafe_lat", type: :hidden, with: "-37.8054")
    expect(page).to have_field("cafe_lng", type: :hidden, with: "144.9817")
  end

  it "shows the form again with errors, and keeps the input, when the cafe name and place are blank" do
    visit "/entries/new"
    fill_in "Cafe name", with: "  "
    fill_in "Note", with: "Trying to write this up."
    choose "👍 Recommend"
    click_on "Save entry"

    expect(page.status_code).to eq 422
    within(:test_id, "cafe-name-field") { expect(page).to have_content("must be filled") }
    within(:test_id, "cafe-place-field") { expect(page).to have_content("must be filled") }
    expect(page).to have_field("Note", with: "Trying to write this up.")
    expect(page).to have_checked_field("👍 Recommend")
    expect(geocoder).not_to have_received(:call)
  end

  it "says so on the place field when the place cannot be found, and keeps the input" do
    allow(geocoder).to receive(:call).and_return(Failure[:not_found])

    write_entry(place: "Nowhere at all")

    expect(page.status_code).to eq 422
    within(:test_id, "cafe-place-field") { expect(page).to have_content("could not be found") }
    expect(page).to have_field("Cafe name", with: "Seven Seeds")
    expect(page).to have_field("Where is it?", with: "Nowhere at all")
    expect(page).to have_field("Note", with: "Excellent single origin pour over.")
    expect(cafes.count).to eq 0
  end

  it "says so when the geocoder is unavailable, and keeps the input" do
    allow(geocoder).to receive(:call).and_return(Failure[:unavailable])

    write_entry

    expect(page.status_code).to eq 503
    expect(page).to have_content("We cannot look up places right now")
    expect(page).to have_field("Cafe name", with: "Seven Seeds")
    expect(page).to have_field("Note", with: "Excellent single origin pour over.")
    expect(cafes.count).to eq 0
  end

  it "adds a new cafe in place of a closed cafe" do
    factory[:cafe, name: "Seven Seed", lat: -37.8016, lng: 144.9836, closed_at: Time.now]

    write_entry(note: "Great coffee.")

    expect(page).to have_flash_message "Entry saved.", type: :notice
    expect(page).to have_no_content("This cafe has closed.")
    expect(cafes.count).to eq 2
  end

  # `cafes.operations.resolve` matches only an open cafe. This stands in for an admin who closes the
  # matched cafe before the entry is saved.
  it "refuses the entry when the matched cafe has just closed" do
    closed = factory[:cafe, name: "Seven Seeds", closed_at: Time.now]
    resolved = Core::Cafes::Operations::Resolve::Resolved.new(cafe: closed, already_listed: true)
    Core::Slice.container.stub("cafes.operations.resolve", instance_double(Core::Cafes::Operations::Resolve, call: Success(resolved)))

    write_entry(note: "Great coffee.")

    expect(page.status_code).to eq 403
    expect(page).to have_content("has closed, so it cannot take new entries")
    expect(page).to have_field("Cafe name", with: "Seven Seeds")
    expect(page).to have_field("Note", with: "Great coffee.")
    expect(cafes.count).to eq 1
    expect(Main::Slice["relations.entries"].count).to eq 0
  end
end
