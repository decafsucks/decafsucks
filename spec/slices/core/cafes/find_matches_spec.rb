# frozen_string_literal: true

RSpec.describe Core::Cafes::FindMatches, :db do
  subject(:find_matches) { Core::Slice["cafes.find_matches"] }

  # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  def area(bounds: nil)
    Geocoding::Result.new(provider: "location_iq", display_name: "Somewhere", lat:, lng:, bounds:)
  end

  def location(area:, pinned: true)
    Core::Cafes::Location.new(lat: (lat if pinned), lng: (lng if pinned), label: ("Here" if pinned), area:)
  end

  it "returns cafes with a similar name, nearest first, wider than the duplicate radius" do
    factory[:cafe, name: "Seven Seeds", address: "Further", lat: lat + 0.008, lng:]
    factory[:cafe, name: "Seven Seeds", address: "Nearer", lat: lat + 0.001, lng:]
    factory[:cafe, name: "Seven Seeds", address: "Too far", lat: lat + 0.01, lng:]
    factory[:cafe, name: "Proud Mary", lat:, lng:]

    found = find_matches.call(name: "Seven Seed", location: location(area: area))

    # With no bounds, the radius is the minimum of 1,000 metres.
    expect(found.map(&:address)).to eq %w[Nearer Further]
  end

  it "searches across the area around the middle of an area that needs a pin" do
    # About 4,500 metres from the centre to a corner.
    bounds = {south: lat - 0.03, north: lat + 0.03, west: lng - 0.03, east: lng + 0.03}
    factory[:cafe, name: "Seven Seeds", address: "In the area", lat: lat + 0.025, lng:]
    factory[:cafe, name: "Seven Seeds", address: "Outside", lat: lat + 0.05, lng:]

    found = find_matches.call(name: "Seven Seeds", location: location(area: area(bounds:), pinned: false))

    expect(found.map(&:address)).to eq ["In the area"]
  end

  it "keeps the radius to at most 10 kilometres" do
    bounds = {south: lat - 1, north: lat + 1, west: lng - 1, east: lng + 1}
    factory[:cafe, name: "Seven Seeds", address: "Across town", lat: lat + 0.2, lng:]

    expect(find_matches.call(name: "Seven Seeds", location: location(area: area(bounds:)))).to eq []
  end

  it "returns at most five cafes" do
    6.times { |i| factory[:cafe, name: "Seven Seeds", lat: lat + (0.001 * i), lng:] }

    expect(find_matches.call(name: "Seven Seeds", location: location(area: area)).length).to eq 5
  end

  it "includes closed cafes" do
    factory[:cafe, name: "Seven Seeds", lat:, lng:, closed_at: Time.now]

    expect(find_matches.call(name: "Seven Seeds", location: location(area: area)).length).to eq 1
  end
end
