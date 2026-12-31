# frozen_string_literal: true

RSpec.describe Core::Cafes::Operations::Resolve, :db do
  subject(:resolve) { Core::Slice["cafes.operations.resolve"] }

  let(:cafes) { Core::Slice["relations.cafes"] }

  # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  let(:location) { {address: "123 Smith St, Melbourne VIC 3000, Australia", lat:, lng:} }

  it "creates a cafe at the given address and point, as not already listed" do
    factory[:cafe, name: "Seven Seeds", lat: lat + 0.006, lng:]
    factory[:cafe, name: "Single Origin", lat:, lng:]

    resolved = resolve.call(name: "Seven Seeds", **location).value!

    expect(resolved.cafe).to have_attributes(
      name: "Seven Seeds",
      name_dmetaphone: "SFNS",
      address: "123 Smith St, Melbourne VIC 3000, Australia",
      lat: -37.8136,
      lng: 144.9631
    )
    expect(resolved.already_listed).to be false
  end

  # The unique index only catches cafes that round to the same 4 decimal places. Such a cafe is
  # always inside the duplicate radius, so the lookup finds it before the insert reaches the index.
  it "returns the existing cafe for a point the unique index treats as the same" do
    existing = factory[:cafe, name: "Seven Seeds", lat:, lng:]

    resolved = resolve.call(name: "Seven Seeds", **location.merge(lat: lat - 0.00004, lng: lng + 0.00004)).value!

    expect(resolved.cafe.id).to eq existing.id
  end

  it "waits for another transaction creating a cafe with the same phonetic key", :truncation do
    db = Core::Slice["db.gateway"].connection
    existing = nil
    other_request = nil

    db.transaction do
      # Take the same lock as `Resolve`, as if another request were creating the cafe.
      db.get(Sequel.function(:pg_advisory_xact_lock, Core::Repos::CafeRepo::FIND_OR_CREATE_LOCK, Sequel.function(:hashtext, "SFNS")))

      other_request = Thread.new { resolve.call(name: "Seven Seeds", **location) }
      sleep 0.2
      expect(other_request.status).to eq "sleep"

      existing = factory[:cafe, name: "Seven Seeds", lat:, lng:]
    end

    expect(other_request.value.value!.cafe.id).to eq existing.id
    expect(cafes.count).to eq 1
  end
end
