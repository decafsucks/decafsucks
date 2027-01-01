# frozen_string_literal: true

RSpec.describe Core::Cafes::FindDuplicates, :db do
  subject(:find_duplicates) { Core::Slice["cafes.find_duplicates"] }

  # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  it "returns cafes with a similar name within 500 metres, nearest first" do
    cafe = factory[:cafe, name: "Seven Seeds", lat:, lng:]
    factory[:cafe, name: "Seven Seed", address: "Further", lat: lat + 0.004, lng:]
    factory[:cafe, name: "Seven Seeds", address: "Nearer", lat: lat + 0.001, lng:]
    factory[:cafe, name: "Seven Seeds", address: "Too far", lat: lat + 0.005, lng:]
    factory[:cafe, name: "Proud Mary", lat:, lng:]

    expect(find_duplicates.call(cafe_id: cafe.id).map(&:address)).to eq %w[Nearer Further]
  end
end
