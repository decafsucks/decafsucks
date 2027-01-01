# frozen_string_literal: true

RSpec.describe Main::Repos::CafeRepo, :db do
  subject(:cafe_repo) { Main::Slice["repos.cafe_repo"] }

  describe "#get" do
    it "returns the cafe with its totals, in one query" do
      cafe = factory[:cafe]
      2.times { factory[:entry, cafe_id: cafe.id] }
      factory[:entry, cafe_id: cafe.id, note: nil]
      factory[:entry]
      2.times { factory[:reckon, cafe_id: cafe.id, value: "recommend"] }
      factory[:reckon, cafe_id: cafe.id, value: "avoid"]
      factory[:reckon, value: "recommend"]

      found = nil
      expect(count_queries { found = cafe_repo.get(cafe.id) }).to eq 1
      expect(found).to have_attributes(id: cafe.id, note_count: 2, recommend_count: 2, avoid_count: 1)
    end
  end

  describe "#near" do
    # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
    let(:lat) { -37.8136 }
    let(:lng) { 144.9631 }

    it "returns at most the limit" do
      3.times { |i| factory[:cafe, name: "Cafe #{i}", lat: lat + (i * 0.001), lng:] }

      expect(cafe_repo.near(lat, lng, limit: 2).map(&:name)).to eq ["Cafe 0", "Cafe 1"]
    end

    it "uses one query, however many cafes it finds" do
      3.times { |i| factory[:cafe, lat: lat + (i * 0.001), lng:] }

      expect(count_queries { cafe_repo.near(lat, lng) }).to eq 1
    end
  end
end
