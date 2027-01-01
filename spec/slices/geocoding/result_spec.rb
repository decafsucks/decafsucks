# frozen_string_literal: true

RSpec.describe Geocoding::Result do
  def result(**attrs)
    described_class.new(provider: "location_iq", display_name: "Somewhere", lat: "-37.8", lng: "144.9", **attrs)
  end

  let(:parts) {
    {
      house_number: "114", street: "Berkeley Street", suburb: "Carlton", locality: "Melbourne",
      region: "Victoria", postcode: "3053", country: "Australia"
    }
  }

  describe "#address_label" do
    it "builds the address from its parts" do
      expect(result(**parts).address_label)
        .to eq "114 Berkeley Street, Carlton, Melbourne, Victoria 3053, Australia"
    end

    it "leaves out missing parts" do
      expect(result(suburb: "Carlton", region: "Victoria", country: "Australia").address_label)
        .to eq "Carlton, Victoria, Australia"
    end

    it "names a place once when its suburb and locality are the same" do
      expect(result(**parts, suburb: "Sydney", locality: "Sydney").address_label)
        .to eq "114 Berkeley Street, Sydney, Victoria 3053, Australia"
    end

    it "leaves out a house number with no street" do
      expect(result(house_number: "114", locality: "Melbourne").address_label).to eq "Melbourne"
    end

    it "is the service's text with no parts" do
      expect(result.address_label).to eq "Somewhere"
    end
  end

  it "is an area unless the service says otherwise" do
    expect(result).to have_attributes(precision: "area", exact?: false)
    expect(result(precision: "exact")).to be_exact
  end
end

RSpec.describe Geocoding::Bounds do
  subject(:bounds) { described_class.new(south: -37.807, north: -37.7905, west: 144.959, east: 144.9746) }

  it "includes the points inside it" do
    expect(bounds.include?(-37.8, 144.967)).to be true
    expect(bounds.include?(-37.81, 144.967)).to be false
    expect(bounds.include?(-37.8, 144.98)).to be false
  end

  it "has a radius from its centre to a corner, in metres" do
    # The box is about 1,835 metres tall and 1,370 metres wide.
    expect(bounds.radius).to be_within(5).of(1_145)
  end
end

RSpec.describe Decafsucks::Geo do
  it "gives the distance between two points in metres" do
    # 0.001 degrees of latitude is about 111 metres.
    expect(described_class.distance(-37.8, 144.9, -37.801, 144.9)).to be_within(0.5).of(111.2)
  end
end
