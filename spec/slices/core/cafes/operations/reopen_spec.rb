# frozen_string_literal: true

RSpec.describe Core::Cafes::Operations::Reopen, :db do
  subject(:reopen) { Core::Slice["cafes.operations.reopen"] }

  # Melbourne.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  # The `cafes_name_dmetaphone_lat_lng_unique` index would refuse this.
  it "fails when an open cafe with a similar name has the same rounded point" do
    # Both points round to -37.8136 and 144.9631.
    other = factory[:cafe, name: "Seven Seed", lat: -37.81364, lng: 144.96314]
    cafe = factory[:cafe, name: "Seven Seeds", lat: -37.81355, lng: 144.9631, closed_at: Time.now]

    result = reopen.call(cafe_id: cafe.id)

    expect(result.failure).to match [:duplicate, have_attributes(id: other.id)]
  end

  it "allows a closed cafe with a similar name at the same point" do
    factory[:cafe, name: "Seven Seed", lat:, lng:, closed_at: Time.now]
    cafe = factory[:cafe, name: "Seven Seeds", lat:, lng:, closed_at: Time.now]

    result = reopen.call(cafe_id: cafe.id)

    expect(result).to be_success
  end

  it "waits for another request that creates an open cafe with the same phonetic key", :truncation do
    cafe_id = factory[:cafe, name: "Seven Seeds", lat:, lng:, closed_at: Time.now].id
    db = Core::Slice["db.gateway"].connection
    other = nil
    other_request = nil

    db.transaction do
      # Take the same lock as `Resolve`, as if another request were creating the cafe.
      db.get(Sequel.function(:pg_advisory_xact_lock, Core::Repos::CafeRepo::FIND_OR_CREATE_LOCK, Sequel.function(:hashtext, "SFNS")))

      other_request = Thread.new { reopen.call(cafe_id:) }
      sleep 0.2
      expect(other_request.status).to eq "sleep"

      other = factory[:cafe, name: "Seven Seed", lat:, lng:]
    end

    expect(other_request.value.failure).to match [:duplicate, have_attributes(id: other.id)]
  end
end
