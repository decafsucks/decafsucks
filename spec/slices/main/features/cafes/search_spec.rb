# frozen_string_literal: true

require "json"

RSpec.describe "Cafes / Search", :web, :db do
  # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  describe "by latitude and longitude" do
    it "lists the cafes nearest first, with distance and counts, and maps them" do
      near = factory[:cafe, name: "Near", lat: lat + 0.001, lng:]
      far = factory[:cafe, name: "Far", lat: lat + 0.02, lng:]
      factory[:cafe, name: "Closed", lat:, lng:, closed_at: Time.now]
      factory[:cafe, name: "Elsewhere", lat: lat + 1, lng:]
      factory[:entry, cafe_id: near.id]
      factory[:reckon, cafe_id: near.id, value: "recommend"]

      visit "/cafes?lat=#{lat}&lng=#{lng}"

      expect(page.status_code).to eq 200
      expect(page.all(:test_id, "cafe-result").map { _1.text.split.join(" ") }).to eq [
        "Near 110 m 1 note 1 recommend",
        "Far 2.2 km No notes yet"
      ]
      expect(page).to have_link("Near", href: "/cafes/#{near.id}")

      map_props = JSON.parse(find("[data-defo-map]")["data-defo-map"])
      expect(map_props["pins"].map { _1["url"] }).to eq ["/cafes/#{near.id}", "/cafes/#{far.id}"]
    end

    it "says when there are no cafes near the point" do
      factory[:cafe, lat: lat + 1, lng:]

      visit "/cafes?lat=#{lat}&lng=#{lng}"

      expect(page).to have_content("No cafes near here.")
      expect(page).to have_no_css("[data-defo-map]")
    end

    it "gives a clear page for a point that is not valid, or half a point" do
      ["lat=north&lng=144.9631", "lat=91&lng=144.9631", "lng=144.9631"].each do |query|
        visit "/cafes?#{query}"

        expect(page.status_code).to eq 422
        expect(page).to have_content("That location is not valid.")
      end
    end
  end

  describe "by place", :container_stubs do
    let(:locate) { instance_double(Geocoding::Locate) }

    before do
      Main::Slice.container.stub("geocoding.locate", locate)
    end

    it "geocodes the place and lists the cafes near it" do
      allow(locate).to receive(:call).with("Melbourne").and_return(Success(
        Geocoding::Result.new(provider: "location_iq", display_name: "Melbourne, Victoria, Australia", lat: lat.to_s, lng: lng.to_s)
      ))
      factory[:cafe, name: "Near", lat: lat + 0.001, lng:]

      visit "/cafes"
      fill_in "Place or address", with: "Melbourne"
      click_on "Search"

      expect(page).to have_current_path("/cafes?near=Melbourne")
      expect(page).to have_css("h2", text: "Cafes near Melbourne, Victoria, Australia")
      expect(page).to have_link("Near")
      expect(page).to have_field("Place or address", with: "Melbourne")
    end

    it "says when the place is not found" do
      allow(locate).to receive(:call).and_return(Failure[:not_found])

      visit "/cafes?near=Nowhere+at+all"

      expect(page.status_code).to eq 200
      expect(page).to have_content("We could not find a place called “Nowhere at all”.")
      expect(page).to have_field("Place or address", with: "Nowhere at all")
      expect(page).to have_no_content("No cafes near here.")
    end

    it "says when the geocoder is unavailable" do
      allow(locate).to receive(:call).and_return(Failure[:unavailable])

      visit "/cafes?near=Melbourne"

      expect(page.status_code).to eq 503
      expect(page).to have_content("We cannot look up places right now.")
      expect(page).to have_field("Place or address", with: "Melbourne")
    end

    it "shows the search form for a blank place, without geocoding" do
      allow(locate).to receive(:call)

      visit "/cafes?near=+"

      expect(page.status_code).to eq 200
      expect(page).to have_field("Place or address")
      expect(locate).not_to have_received(:call)
    end

    it "searches by the point when given both a point and a place" do
      allow(locate).to receive(:call)
      factory[:cafe, name: "Near", lat:, lng:]

      visit "/cafes?lat=#{lat}&lng=#{lng}&near=Sydney"

      expect(page).to have_link("Near")
      expect(locate).not_to have_received(:call)
    end
  end
end
