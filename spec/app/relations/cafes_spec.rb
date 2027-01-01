# frozen_string_literal: true

RSpec.describe Decafsucks::Relations::Cafes, :db do
  subject(:cafes) { Hanami.app["relations.cafes"] }

  describe "#near" do
    # Melbourne. Here 0.001 degrees of latitude is about 111 metres, and 0.001 degrees of longitude
    # is about 88 metres.
    let(:lat) { -37.8136 }
    let(:lng) { 144.9631 }

    it "returns cafes within the radius, nearest first, for float or decimal coordinates" do
      factory[:cafe, name: "Far", lat: lat + 0.0008, lng:]
      factory[:cafe, name: "Near", lat:, lng: lng + 0.0002]
      factory[:cafe, name: "Middle", lat: lat - 0.0005, lng:]

      expect(cafes.near(lat, lng, within: 100).to_a.map { _1[:name] }).to eq %w[Near Middle Far]
      expect(cafes.near(BigDecimal(lat.to_s), BigDecimal(lng.to_s), within: 100).to_a.map { _1[:name] }).to eq %w[Near Middle Far]
    end

    it "uses the true distance and not the corners of the bounding box" do
      # About 78 metres north and 71 metres east: inside the 100 metre box, but 105 metres away.
      factory[:cafe, name: "Corner", lat: lat + 0.0007, lng: lng + 0.0008]

      expect(cafes.near(lat, lng, within: 100).to_a).to be_empty
    end
  end
end
