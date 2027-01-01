# frozen_string_literal: true

RSpec.describe Core::Cafes::Operations::Merge, :db do
  subject(:merge) { Core::Slice["cafes.operations.merge"] }

  let(:reckons) { Core::Slice["relations.reckons"] }

  it "moves the reckons, and keeps the kept cafe's reckon for a person with both" do
    kept = factory[:cafe]
    other = factory[:cafe]
    jane = factory[:user]
    sam = factory[:user]
    factory[:entry, cafe_id: other.id, user_id: jane.id]
    factory[:entry, cafe_id: other.id, user_id: sam.id]
    factory[:entry, cafe_id: kept.id, user_id: sam.id]
    factory[:reckon, cafe_id: other.id, user_id: jane.id, value: "recommend"]
    factory[:reckon, cafe_id: other.id, user_id: sam.id, value: "recommend"]
    factory[:reckon, cafe_id: kept.id, user_id: sam.id, value: "avoid"]

    merge.call(cafe_id: other.id, into_cafe_id: kept.id)

    expect(reckons.where(cafe_id: kept.id).pluck(:user_id, :value)).to contain_exactly(
      [jane.id, "recommend"],
      [sam.id, "avoid"]
    )
  end
end
