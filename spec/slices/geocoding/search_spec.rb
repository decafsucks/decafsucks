# frozen_string_literal: true

RSpec.describe Geocoding::Search do
  subject(:search) { described_class.new(services: [first, second], logger:, cache:) }

  let(:first) { instance_double(Geocoding::Services::Service, name: "first") }
  let(:second) { instance_double(Geocoding::Services::Service, name: "second") }
  let(:logger) { double("logger", warn: nil, error: nil) }

  # Passes every lookup through to the services. See `cache_spec.rb` for the cache.
  let(:cache) {
    Class.new {
      def search(_query) = yield
      def reverse(_lat, _lng) = yield
    }.new
  }

  let(:result) {
    Geocoding::Result.new(provider: "second", display_name: "Sigulda, Latvia", lat: "57.15", lng: "24.85")
  }

  describe "#search" do
    it "returns the first service's results" do
      allow(first).to receive(:search).with("sigulda").and_return([result])
      allow(second).to receive(:search)

      expect(search.search("sigulda")).to eq Success([result])
      expect(second).not_to have_received(:search)
    end

    it "returns empty results when no place matches, without trying the next service" do
      allow(first).to receive(:search).and_return([])
      allow(second).to receive(:search)

      expect(search.search("nowhere at all")).to eq Success([])
      expect(second).not_to have_received(:search)
    end

    it "moves to the next service when one fails, and logs the failover" do
      allow(first).to receive(:search).and_raise(Geocoding::Services::Error, "timed out")
      allow(second).to receive(:search).with("sigulda").and_return([result])

      expect(search.search("sigulda")).to eq Success([result])
      expect(logger).to have_received(:warn).with(/first failed: timed out/)
    end

    it "returns an unavailable failure when every service fails" do
      allow(first).to receive(:search).and_raise(Geocoding::Services::Error, "timed out")
      allow(second).to receive(:search).and_raise(Geocoding::Services::Error, "status 500")

      expect(search.search("sigulda")).to eq Failure[:unavailable]
      expect(logger).to have_received(:warn).twice
      expect(logger).to have_received(:error).with(/every service/)
    end
  end

  describe "#reverse" do
    it "returns the first service's results" do
      allow(first).to receive(:reverse).with(57.15, 24.85).and_return([result])

      expect(search.reverse(57.15, 24.85)).to eq Success([result])
    end

    it "moves to the next service when one fails" do
      allow(first).to receive(:reverse).and_raise(Geocoding::Services::Error, "timed out")
      allow(second).to receive(:reverse).and_return([result])

      expect(search.reverse(57.15, 24.85)).to eq Success([result])
    end

    it "returns an unavailable failure when every service fails" do
      allow(first).to receive(:reverse).and_raise(Geocoding::Services::Error, "timed out")
      allow(second).to receive(:reverse).and_raise(Geocoding::Services::Error, "timed out")

      expect(search.reverse(57.15, 24.85)).to eq Failure[:unavailable]
    end
  end

  context "with the cache", :db do
    subject(:search) { described_class.new(services: [first, second], logger:) }

    it "calls the services on a miss, and answers a repeated search from the cache" do
      allow(first).to receive(:search).and_return([result])

      expect(search.search("sigulda")).to eq Success([result])
      expect(search.search("Sigulda")).to eq Success([result])
      expect(first).to have_received(:search).once
    end
  end
end
