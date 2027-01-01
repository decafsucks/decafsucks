# frozen_string_literal: true

require "json"

# The location panel's HTML fragment, as the entry form's script fetches it. See
# `location_panel_js_spec.rb` for the panel in a browser.
RSpec.describe "Entries / Location panel for a new cafe", :web, :db, :container_stubs do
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

  let(:geocoder) { instance_double(Geocoding::Locate, call: Success(berkeley_st), at: Success(at_pin)) }

  def panel(**params)
    visit "/entries/location?#{Rack::Utils.build_query(params)}"
  end

  def map_props = JSON.parse(find("[data-defo-map]")["data-defo-map"])

  before do
    Core::Slice.container.stub("geocoding.locate", geocoder)
  end

  context "when signed in" do
    before { sign_in }

    it "shows an exact place on a movable map, with the address we will save" do
      panel(cafe_name: "Seven Seeds", cafe_place: "114 Berkeley St")

      expect(page.status_code).to eq 200
      # A fragment, with no layout.
      expect(page.body).not_to match(/<html|<body|<header/)
      expect(page).to have_css("[data-location-address]", text: "114 Berkeley Street, Carlton VIC 3053, Australia")
      expect(page).to have_no_content("Drag the pin")
      expect(map_props).to include(
        "pins" => [{"lat" => -37.8017, "lng" => 144.9627, "label" => "114 Berkeley Street, Carlton VIC 3053, Australia"}],
        "movable" => true
      )
      expect(map_props).not_to have_key("bounds")
      expect(geocoder).to have_received(:call).with("114 Berkeley St", name: "Seven Seeds")
    end

    it "asks for the pin when it found only an area, and shows the area" do
      allow(geocoder).to receive(:call).and_return(Success(carlton))

      panel(cafe_name: "Seven Seeds", cafe_place: "Carlton")

      expect(page.status_code).to eq 200
      expect(page).to have_content("Drag the pin to the cafe")
      expect(page).to have_no_css("[data-location-address]")
      expect(map_props).to include(
        "pins" => [a_hash_including("lat" => -37.8001, "lng" => 144.9671)],
        "bounds" => {"south" => -37.807, "north" => -37.7905, "west" => 144.959, "east" => 144.9746}
      )
    end

    it "shows the address for a pin" do
      allow(geocoder).to receive(:call).and_return(Success(carlton))

      panel(cafe_name: "Seven Seeds", cafe_place: "Carlton", cafe_lat: "-37.8", cafe_lng: "144.967")

      expect(page).to have_css("[data-location-address]", text: "Lygon Street, Carlton, Victoria")
      expect(map_props["pins"]).to eq [{"lat" => -37.8, "lng" => 144.967, "label" => "Lygon Street, Carlton, Victoria"}]
      expect(map_props).not_to have_key("bounds")
    end

    it "lists similar cafes in the area, each with a button to choose it" do
      open_cafe = factory[:cafe, name: "Seven Seeds", address: "114 Berkeley St", lat: -37.8017, lng: 144.9627]
      factory[:cafe, name: "Seven Seeds", address: "1 Old St", lat: -37.8030, lng: 144.9627, closed_at: Time.now]
      factory[:cafe, name: "Proud Mary", lat: -37.8017, lng: 144.9627]

      panel(cafe_name: "Seven Seed", cafe_place: "114 Berkeley St")

      within(:test_id, "similar-cafes") do
        items = all(:test_id, "similar-cafe")
        expect(items.map { _1.find(:test_id, "similar-cafe-name").text }).to eq ["Seven Seeds, 114 Berkeley St", "Seven Seeds, 1 Old St"]
        expect(page).to have_no_link
        expect(items[0].find_button("Choose this cafe")["data-entry-path"]).to eq "/cafes/#{open_cafe.id}/entries"
        expect(items[1]).to have_content("(closed)")
        expect(items[1]).to have_no_button("Choose this cafe")
      end
    end

    it "lists no cafes without a name" do
      factory[:cafe, name: "Seven Seeds", lat: -37.8017, lng: 144.9627]

      panel(cafe_name: "", cafe_place: "114 Berkeley St")

      expect(page).to have_no_selector(:test_id, "similar-cafes")
    end

    it "says so when the place cannot be found" do
      allow(geocoder).to receive(:call).and_return(Failure[:not_found])

      panel(cafe_name: "Seven Seeds", cafe_place: "Nowhere at all")

      expect(page.status_code).to eq 200
      expect(page).to have_content("We could not find that place")
      expect(page).to have_no_css("[data-defo-map]")
    end

    it "says so when the geocoder is unavailable" do
      allow(geocoder).to receive(:call).and_return(Failure[:unavailable])

      panel(cafe_name: "Seven Seeds", cafe_place: "114 Berkeley St")

      expect(page.status_code).to eq 503
      expect(page).to have_content("We cannot look up places right now")
      expect(page).to have_no_css("[data-defo-map]")
    end

    it "refuses a pin that is not a point, without a lookup" do
      panel(cafe_name: "Seven Seeds", cafe_place: "Carlton", cafe_lat: "-97", cafe_lng: "144.967")

      expect(page.status_code).to eq 422
      expect(geocoder).not_to have_received(:call)
    end
  end

  it "answers 401 without a sign-in, and does not redirect" do
    page.driver.options[:follow_redirects] = false

    panel(cafe_name: "Seven Seeds", cafe_place: "114 Berkeley St")

    expect(page.status_code).to eq 401
    expect(geocoder).not_to have_received(:call)
  ensure
    page.driver.options[:follow_redirects] = true
  end
end
