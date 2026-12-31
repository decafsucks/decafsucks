# frozen_string_literal: true

# The location panel on the entry form for a new cafe, in a browser. See `location_panel_spec.rb`
# for the panel's fragment in each state.
RSpec.describe "Entries / Location panel in a browser", :web, :db, :js, :container_stubs do
  let(:berkeley_st) do
    Geocoding::Result.new(
      provider: "location_iq",
      display_name: "114 Berkeley Street, Carlton VIC 3053, Australia",
      lat: "-37.8017",
      lng: "144.9627",
      precision: "exact"
    )
  end

  let(:carlton) do
    Geocoding::Result.new(
      provider: "location_iq",
      display_name: "Carlton, Victoria, Australia",
      lat: "-37.8001",
      lng: "144.9671",
      precision: "area",
      bounds: {south: -37.807, north: -37.7905, west: 144.959, east: 144.9746}
    )
  end

  let(:at_pin) do
    Geocoding::Result.new(
      provider: "location_iq", display_name: "9 Lygon St", lat: "-37.8", lng: "144.967",
      street: "Lygon Street", locality: "Carlton", region: "Victoria"
    )
  end

  let(:places) { {"114 Berkeley St" => berkeley_st, "Carlton" => carlton} }

  let(:geocoder) { instance_double(Geocoding::Locate) }

  let(:cafes) { Main::Slice["relations.cafes"] }

  before do
    allow(geocoder).to receive(:call) { |query, **| places.key?(query) ? Success(places[query]) : Failure[:not_found] }
    allow(geocoder).to receive(:at).and_return(Success(at_pin))
    Core::Slice.container.stub("geocoding.locate", geocoder)

    sign_in
  end

  def panel = find("[data-location-panel]")

  def pin = [find("#cafe-lat", visible: false).value, find("#cafe-lng", visible: false).value]

  it "shows the panel after a pause in typing, with one lookup for the typed place" do
    visit "/entries/new"
    fill_in "Cafe name", with: "Seven Seeds"
    fill_in "Where is it?", with: "114 Berkeley St"

    within(panel) do
      expect(page).to have_css("[data-location-address]", text: "114 Berkeley Street, Carlton VIC 3053, Australia")
      expect(page).to have_css(".leaflet-marker-icon", count: 1)
    end
    expect(geocoder).to have_received(:call).with("114 Berkeley St", name: "Seven Seeds").once
    expect(geocoder).not_to have_received(:call).with("114 Berkeley", any_args)
    expect(pin).to eq ["", ""]
  end

  it "moves the pin with a click on the map, updates the address on the same map, and posts the pin" do
    visit "/entries/new"
    fill_in "Cafe name", with: "Seven Seeds"
    fill_in "Where is it?", with: "Carlton"
    expect(panel).to have_content("Drag the pin to the cafe")

    # Mark the map's element, to show later that the panel kept the same map.
    page.execute_script("document.querySelector('[data-location-panel] [data-defo-map]').dataset.first = 'yes'")

    click_at(panel.find("[data-defo-map]"), x: 120, y: 200)

    within(panel) do
      expect(page).to have_css("[data-location-address]", text: "Lygon Street, Carlton, Victoria")
      expect(page).to have_no_content("Drag the pin")
      expect(page).to have_css("[data-defo-map][data-first=yes]")
      expect(page).to have_css(".leaflet-marker-icon", count: 1)
    end

    lat, lng = pin
    expect(lat).to match(/\A-37\.\d{6}\z/)
    expect(lng).to match(/\A144\.\d{6}\z/)
    expect(geocoder).to have_received(:at).with(lat.to_f, lng.to_f)

    fill_in "Note", with: "Excellent single origin pour over."
    click_on "Save entry"

    expect(page).to have_flash_message "Entry saved.", type: :notice
    expect(cafes.to_a).to contain_exactly(
      a_hash_including(name: "Seven Seeds", address: "Lygon Street, Carlton, Victoria", lat: BigDecimal(lat), lng: BigDecimal(lng))
    )
  end

  it "moves the pin with a drag" do
    visit "/entries/new"
    fill_in "Cafe name", with: "Seven Seeds"
    fill_in "Where is it?", with: "Carlton"
    expect(panel).to have_content("Drag the pin to the cafe")
    expect(pin).to eq ["", ""]

    drag_by(panel.find(".leaflet-marker-icon"), x: 80, y: -60)

    expect(panel).to have_css("[data-location-address]", text: "Lygon Street, Carlton, Victoria")
    lat, lng = pin
    # The pin started at the centre of the area, and went right (east) and up (north).
    expect(lat.to_f).to be > -37.8001
    expect(lng.to_f).to be > 144.9671
  end

  it "clears the pin when the typed place changes" do
    visit "/entries/new"
    fill_in "Cafe name", with: "Seven Seeds"
    fill_in "Where is it?", with: "Carlton"
    expect(panel).to have_content("Drag the pin to the cafe")
    click_at(panel.find("[data-defo-map]"), x: 120, y: 200)
    expect(panel).to have_css("[data-location-address]", text: "Lygon Street")
    expect(pin).not_to eq ["", ""]

    fill_in "Where is it?", with: "114 Berkeley St"

    expect(pin).to eq ["", ""]
    expect(panel).to have_css("[data-location-address]", text: "114 Berkeley Street, Carlton VIC 3053, Australia")
  end

  it "locks the form to a similar cafe that is already listed, and saves the entry to it" do
    existing = factory[:cafe, name: "Seven Seeds", address: "114 Berkeley St, Carlton", lat: -37.8017, lng: 144.9627]
    jane = Main::Slice["relations.users"].one
    factory[:entry, user_id: jane[:id], cafe_id: existing.id, note: nil]
    factory[:reckon, user_id: jane[:id], cafe_id: existing.id, value: "avoid"]

    visit "/entries/new"
    fill_in "Cafe name", with: "Seven Seed"
    fill_in "Where is it?", with: "114 Berkeley St"
    within(panel) { click_on "Choose this cafe" }

    # The form shows the reckon that the person has on the chosen cafe.
    expect(page).to have_checked_field("👎 Avoid")
    expect(page).to have_content("Logging Seven Seeds, 114 Berkeley St, Carlton")
    expect(page).to have_no_field("Cafe name")
    expect(page).to have_no_css("[data-location-panel] [data-defo-map]")

    fill_in "Note", with: "Excellent single origin pour over."
    choose "👍 Recommend"

    # Changing the cafe brings back the cafe fields and the panel, and keeps the entry and the reckon
    # that the person chose.
    click_on "Change cafe"
    expect(page).to have_checked_field("👍 Recommend")
    expect(page).to have_field("Cafe name", with: "Seven Seed")
    expect(page).to have_field("Where is it?", with: "114 Berkeley St")
    expect(page).to have_field("Note", with: "Excellent single origin pour over.")
    within(panel) { click_on "Choose this cafe" }

    click_on "Save entry"

    expect(page).to have_current_path("/cafes/#{existing.id}")
    expect(page).to have_flash_message "Entry saved.", type: :notice
    expect(page).to have_content("Excellent single origin pour over.")
    expect(page).to have_content("👍 Recommend")
    expect(cafes.count).to eq 1
  end

  it "puts the pin at the person's location with \"My location\"" do
    visit "/entries/new"
    allow_location(-37.8, 144.967)
    fill_in "Cafe name", with: "Seven Seeds"

    click_on "My location"

    expect(panel).to have_css("[data-location-address]", text: "Lygon Street, Carlton, Victoria")
    expect(pin).to eq ["-37.800000", "144.967000"]
    expect(find_field("Where is it?").value).to eq ""

    fill_in "Note", with: "Writing this at the counter."
    click_on "Save entry"

    expect(page).to have_flash_message "Entry saved.", type: :notice
    expect(cafes.to_a).to contain_exactly(
      a_hash_including(address: "Lygon Street, Carlton, Victoria", lat: BigDecimal("-37.8"), lng: BigDecimal("144.967"))
    )
  end
end
