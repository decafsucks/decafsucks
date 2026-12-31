# frozen_string_literal: true

RSpec.describe Geocoding::Locate do
  subject(:locate) { described_class.new(geocoder:) }

  let(:geocoder) { instance_double(Geocoding::Search) }

  def result(name, precision: "exact", lat: "-37.8", lng: "144.9", bounds: nil)
    Geocoding::Result.new(provider: "location_iq", display_name: name, lat:, lng:, precision:, bounds:)
  end

  # Carlton, in Melbourne.
  let(:carlton) {
    result(
      "Carlton, Victoria", precision: "area", lat: "-37.8001", lng: "144.9671",
      bounds: {south: -37.807, north: -37.7905, west: 144.959, east: 144.9746}
    )
  }

  describe "#call" do
    it "returns the best match" do
      allow(geocoder).to receive(:search).with("Fitzroy").and_return(Success([result("Fitzroy, VIC"), result("Fitzroy, NSW")]))

      expect(locate.call("Fitzroy")).to eq Success(result("Fitzroy, VIC"))
    end

    it "fails with not found when nothing matches, or unavailable when the geocoder cannot answer" do
      allow(geocoder).to receive(:search).and_return(Success([]))

      expect(locate.call("Nowhere")).to eq Failure[:not_found]
      expect(locate.call("Nowhere", name: "Seven Seeds")).to eq Failure[:not_found]

      allow(geocoder).to receive(:search).and_return(Failure[:unavailable])

      expect(locate.call("Fitzroy")).to eq Failure[:unavailable]
    end

    context "with a name" do
      let(:seven_seeds) { result("Seven Seeds, 114 Berkeley Street, Carlton", lat: "-37.8017", lng: "144.9627") }

      before do
        allow(geocoder).to receive(:search).with("Carlton").and_return(Success([carlton]))
      end

      it "does not look up the name when the place is exact" do
        exact = result("114 Berkeley Street, Carlton")
        allow(geocoder).to receive(:search).with("114 Berkeley Street").and_return(Success([exact]))

        expect(locate.call("114 Berkeley Street", name: "Seven Seeds")).to eq Success(exact)
        expect(geocoder).to have_received(:search).once
      end

      it "takes an exact match for the name inside the place's area" do
        allow(geocoder).to receive(:search).with("Seven Seeds, Carlton").and_return(Success([seven_seeds]))

        expect(locate.call("Carlton", name: "Seven Seeds")).to eq Success(seven_seeds)
      end

      it "skips a match for the name outside the place's area" do
        sydney = result("Seven Seeds, Sydney", lat: "-33.86", lng: "151.21")
        allow(geocoder).to receive(:search).with("Seven Seeds, Carlton").and_return(Success([sydney]))

        expect(locate.call("Carlton", name: "Seven Seeds")).to eq Success(carlton)
      end

      it "skips a match for the name that is not exact" do
        street = result("Berkeley Street, Carlton", precision: "street", lat: "-37.8005", lng: "144.9629")
        allow(geocoder).to receive(:search).with("Seven Seeds, Carlton").and_return(Success([street]))

        expect(locate.call("Carlton", name: "Seven Seeds")).to eq Success(carlton)
      end

      it "keeps the place when the name lookup fails" do
        allow(geocoder).to receive(:search).with("Seven Seeds, Carlton").and_return(Failure[:unavailable])

        expect(locate.call("Carlton", name: "Seven Seeds")).to eq Success(carlton)
      end

      it "does not look up the name when the place has no bounds" do
        no_bounds = result("Carlton, Victoria", precision: "area")
        allow(geocoder).to receive(:search).with("Carlton").and_return(Success([no_bounds]))

        expect(locate.call("Carlton", name: "Seven Seeds")).to eq Success(no_bounds)
        expect(geocoder).to have_received(:search).once
      end
    end
  end

  describe "#at" do
    it "returns the place at the point, or not found, or unavailable" do
      allow(geocoder).to receive(:reverse).with(-37.8, 144.9).and_return(Success([carlton]))
      allow(geocoder).to receive(:reverse).with(0, 0).and_return(Success([]))
      allow(geocoder).to receive(:reverse).with(1, 1).and_return(Failure[:unavailable])

      expect(locate.at(-37.8, 144.9)).to eq Success(carlton)
      expect(locate.at(0, 0)).to eq Failure[:not_found]
      expect(locate.at(1, 1)).to eq Failure[:unavailable]
    end
  end
end
