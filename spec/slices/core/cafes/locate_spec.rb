# frozen_string_literal: true

RSpec.describe Core::Cafes::Locate do
  # The real `Geocoding::Locate` over a fake search, so these specs cover the whole rule, including
  # the lookup by name.
  subject(:locate) { described_class.new(geocoder: Geocoding::Locate.new(geocoder: search)) }

  let(:search) { instance_double(Geocoding::Search) }

  def result(name, lat:, lng:, precision: "exact", **attrs)
    Geocoding::Result.new(provider: "location_iq", display_name: name, lat:, lng:, precision:, **attrs)
  end

  let(:address) { result("114 Berkeley Street, Carlton VIC 3053", lat: "-37.8017", lng: "144.9627") }

  let(:carlton) {
    result(
      "Carlton, Victoria", precision: "area", lat: "-37.8001", lng: "144.9671",
      bounds: {south: -37.807, north: -37.7905, west: 144.959, east: 144.9746}
    )
  }

  let(:lygon_st) {
    result(
      "1, Lygon Street, Carlton", lat: "-37.8", lng: "144.97",
      house_number: "1", street: "Lygon Street", locality: "Melbourne", region: "Victoria"
    )
  }

  before do
    allow(search).to receive(:search).with("114 Berkeley Street").and_return(Success([address]))
    allow(search).to receive(:search).with("Carlton").and_return(Success([carlton]))
    allow(search).to receive(:search).with("Seven Seeds, Carlton").and_return(Success([]))
    allow(search).to receive(:reverse).and_return(Success([lygon_st]))
  end

  describe "with no pin" do
    it "places the cafe at an exact match for its name inside a vague place" do
      cafe = result("Seven Seeds, 114 Berkeley Street, Carlton", lat: "-37.8017", lng: "144.9627")
      allow(search).to receive(:search).with("Seven Seeds, Carlton").and_return(Success([cafe]))

      location = locate.call(name: "Seven Seeds", place: "Carlton").value!

      expect(location).to have_attributes(lat: cafe.lat, lng: cafe.lng, label: cafe.display_name, area: cafe)
    end

    it "needs a pin when the match for its name is outside the place's area" do
      elsewhere = result("Seven Seeds, Sydney", lat: "-33.86", lng: "151.21")
      allow(search).to receive(:search).with("Seven Seeds, Carlton").and_return(Success([elsewhere]))

      location = locate.call(name: "Seven Seeds", place: "Carlton").value!

      expect(location.needs_point?).to be true
    end

    it "needs a pin for a vague place, and gives the area to show" do
      location = locate.call(name: "Seven Seeds", place: "Carlton").value!

      expect(location).to have_attributes(needs_point?: true, lat: nil, lng: nil, label: nil, area: carlton)
      expect(location.centre).to eq [carlton.lat, carlton.lng]
    end

    it "needs a pin for a street with no house number" do
      street = result("Berkeley Street, Carlton", precision: "street", lat: "-37.8005", lng: "144.9629")
      allow(search).to receive(:search).with("Berkeley Street").and_return(Success([street]))

      expect(locate.call(name: nil, place: "Berkeley Street").value!.needs_point?).to be true
    end

    it "fails with not found for no text, without a lookup" do
      allow(search).to receive(:search)

      expect(locate.call(name: "Seven Seeds", place: nil)).to eq Failure[:not_found]
      expect(search).not_to have_received(:search)
    end
  end

  describe "with a pin" do
    it "keeps the exact place's address when the pin is near it" do
      # About 30 metres south of the address.
      location = locate.call(name: "Seven Seeds", place: "114 Berkeley Street", lat: -37.80197, lng: 144.9627).value!

      expect(location).to have_attributes(lat: -37.80197, lng: 144.9627, label: address.display_name)
      expect(search).not_to have_received(:reverse)
    end

    it "labels a pin away from the exact place by the address of what is there" do
      # About 200 metres from the address.
      location = locate.call(name: "Seven Seeds", place: "114 Berkeley Street", lat: -37.8, lng: 144.9637).value!

      expect(location).to have_attributes(lat: -37.8, lng: 144.9637, label: "1 Lygon Street, Melbourne, Victoria")
      expect(search).to have_received(:reverse).with(-37.8, 144.9637)
    end

    it "labels a pin in a vague place by what is there" do
      location = locate.call(name: "Seven Seeds", place: "Carlton", lat: -37.8, lng: 144.967).value!

      expect(location).to have_attributes(needs_point?: false, label: "1 Lygon Street, Melbourne, Victoria", area: carlton)
    end

    it "falls back to the area's name when the lookup at the pin fails" do
      allow(search).to receive(:reverse).and_return(Failure[:unavailable])

      location = locate.call(name: "Seven Seeds", place: "Carlton", lat: -37.8, lng: 144.967).value!

      expect(location.label).to eq "Carlton, Victoria"
    end

    it "falls back to the area's name when nothing is at the pin" do
      allow(search).to receive(:reverse).and_return(Success([]))

      location = locate.call(name: "Seven Seeds", place: "Carlton", lat: -37.8, lng: 144.967).value!

      expect(location.label).to eq "Carlton, Victoria"
    end

    it "falls back to the typed text when the geocoder is unavailable" do
      allow(search).to receive(:search).and_return(Failure[:unavailable])
      allow(search).to receive(:reverse).and_return(Failure[:unavailable])

      location = locate.call(name: "Seven Seeds", place: "Carlton", lat: -37.8, lng: 144.967).value!

      expect(location).to have_attributes(lat: -37.8, lng: 144.967, label: "Carlton", area: nil)
    end

    it "falls back to the point with no typed text" do
      allow(search).to receive(:reverse).and_return(Failure[:unavailable])

      location = locate.call(name: "Seven Seeds", place: nil, lat: -37.8, lng: 144.967).value!

      expect(location.label).to eq "-37.80000, 144.96700"
    end
  end
end
