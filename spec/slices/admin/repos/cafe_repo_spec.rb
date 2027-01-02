# frozen_string_literal: true

RSpec.describe Admin::Repos::CafeRepo, :db do
  subject(:cafe_repo) { Admin::Slice["repos.cafe_repo"] }

  describe "#latest" do
    it "counts entries without a query per cafe" do
      cafe = factory[:cafe, created_at: Time.now - 60]
      2.times { factory[:cafe] }
      2.times { factory[:entry, cafe_id: cafe.id] }

      found = nil
      # One query for the cafes, and one to count them for the page links.
      expect(count_queries { found = cafe_repo.latest.tap(&:next_page) }).to eq 2
      expect(found.map(&:entry_count)).to eq [0, 0, 2]
    end
  end
end
