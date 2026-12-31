# frozen_string_literal: true

RSpec.describe Main::Repos::EntryRepo, :db do
  subject(:entry_repo) { Main::Slice["repos.entry_repo"] }

  describe "#noted_for_cafe" do
    it "returns the cafe's entries that have a note, with their authors and reckons, newest first, with no query per entry" do
      cafe = factory[:cafe]
      jane = factory[:user, name: "Jane Bean"]
      factory[:entry, cafe_id: cafe.id, user_id: jane.id, note: "Older", visited_on: Date.new(2024, 1, 1)]
      factory[:entry, cafe_id: cafe.id, note: "Newer", visited_on: Date.new(2024, 2, 1)]
      # An undated entry goes by the day it was logged.
      factory[:entry, cafe_id: cafe.id, note: "Undated", visited_on: nil, created_at: Time.new(2024, 1, 15, 9)]
      factory[:entry, cafe_id: cafe.id, note: nil]
      factory[:entry, note: "Other cafe"]
      factory[:reckon, cafe_id: cafe.id, user_id: jane.id, value: "avoid"]
      factory[:reckon, user_id: jane.id]

      entries = nil
      queries = count_queries { entries = entry_repo.noted_for_cafe(cafe.id) }

      expect(entries.map(&:note)).to eq %w[Newer Undated Older]
      expect(entries.map(&:reckon)).to eq [nil, nil, "avoid"]
      expect(entries[2].user.name).to eq "Jane Bean"
      # One query for the entries and one for their authors.
      expect(queries).to eq 2
    end
  end
end
