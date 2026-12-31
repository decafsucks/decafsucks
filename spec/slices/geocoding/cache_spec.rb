# frozen_string_literal: true

RSpec.describe Geocoding::Cache, :db do
  subject(:cache) { described_class.new(settings:) }

  let(:settings) { double("settings", geocoding_cache_max_age: 60) }
  let(:result) {
    Geocoding::Result.new(
      provider: "location_iq",
      display_name: "Sigulda, Siguldas novads, LV-2150, Latvia",
      lat: "57.1540561",
      lng: "24.8567141",
      precision: "street",
      street: "Pils iela",
      locality: "Sigulda",
      country_code: "LV",
      bounds: {south: 57.1330047, north: 57.1890902, west: 24.7853086, east: 24.9028577}
    )
  }

  describe "#search" do
    it "yields on a miss, and returns the yielded result" do
      expect(cache.search("Sigulda") { Success([result]) }).to eq Success([result])
    end

    it "answers a repeated query from the cache, without yielding" do
      cache.search("Sigulda") { Success([result]) }

      expect { |block| cache.search("Sigulda", &block) }.not_to yield_control
      expect(cache.search("Sigulda") { raise "not cached" }).to eq Success([result])
    end

    it "keeps every attribute of a result" do
      cache.search("Sigulda") { Success([result]) }

      cached = cache.search("Sigulda") { raise "not cached" }.value!.first
      expect(cached.to_h).to eq result.to_h
    end

    it "treats queries that differ only in case and spacing as the same" do
      cache.search("Sigulda,  Latvia") { Success([result]) }

      expect(cache.search("  sigulda, latvia ") { raise "not cached" }).to eq Success([result])
    end

    it "keeps an empty answer" do
      cache.search("nowhere at all") { Success([]) }

      expect(cache.search("nowhere at all") { raise "not cached" }).to eq Success([])
    end

    it "does not keep a failure" do
      cache.search("Sigulda") { Failure[:unavailable] }

      expect(cache.search("Sigulda") { Success([result]) }).to eq Success([result])
    end

    it "does not answer from an entry older than the age limit" do
      cache.search("Sigulda") { Success([]) }
      expired = described_class.new(settings: double("settings", geocoding_cache_max_age: 0))

      expect(expired.search("Sigulda") { Success([result]) }).to eq Success([result])
      expect(cache.search("Sigulda") { raise "not refreshed" }).to eq Success([result])
    end

    it "deletes expired entries when it keeps a new one" do
      entries = Geocoding::Slice["relations.cache_entries"]
      cache.search("Sigulda") { Success([result]) }
      entries.dataset.update(created_at: Time.now.utc - 3600)

      cache.search("Riga") { Success([]) }

      expect(entries.to_a.map { _1[:key] }).to eq ["riga"]
    end
  end

  describe "#reverse" do
    it "answers a repeated point from the cache, without yielding" do
      cache.reverse(57.1540561, 24.8567141) { Success([result]) }

      expect(cache.reverse("57.154056", "24.856714") { raise "not cached" }).to eq Success([result])
    end

    it "keeps search and reverse entries apart" do
      cache.reverse(57.15, 24.85) { Success([result]) }

      expect(cache.search("57.15000,24.85000") { Success([]) }).to eq Success([])
    end
  end
end
