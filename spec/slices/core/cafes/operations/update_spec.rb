# frozen_string_literal: true

RSpec.describe Core::Cafes::Operations::Update, :db do
  subject(:update) { Core::Slice["cafes.operations.update"] }

  let(:cafes) { Core::Slice["relations.cafes"] }

  # Melbourne. Here 0.001 degrees of latitude is about 111 metres.
  let(:lat) { -37.8136 }
  let(:lng) { 144.9631 }

  let(:cafe) { factory[:cafe, name: "Proud Mary", address: "172 Oxford St", lat:, lng:] }

  let(:input) { {name: "Seven Seeds", address: "114 Berkeley St", lat: "-37.80175", lng: "144.96415"} }

  it "updates the cafe and its phonetic key" do
    updated = update.call(input, cafe_id: cafe.id).value!

    expect(updated).to have_attributes(
      id: cafe.id,
      name: "Seven Seeds",
      name_dmetaphone: "SFNS",
      address: "114 Berkeley St",
      lat: -37.80175,
      lng: 144.96415
    )
  end

  it "allows a cafe to move near another cafe with a similar name" do
    factory[:cafe, name: "Seven Seeds", lat:, lng:]

    result = update.call(input.merge(lat: (lat + 0.001).to_s, lng: lng.to_s), cafe_id: cafe.id)

    expect(result).to be_success
  end

  # The `cafes_name_dmetaphone_lat_lng_unique` index would refuse these.
  describe "a similar name at another cafe's rounded point" do
    let!(:other) { factory[:cafe, name: "Seven Seeds", lat: -37.81355, lng: 144.9631] }

    it "fails with the other cafe" do
      # Both points round to -37.8136 and 144.9631. Postgres rounds a 5 away from zero.
      result = update.call(input.merge(name: "Seven Seed", lat: "-37.81364", lng: "144.96314"), cafe_id: cafe.id)

      expect(result.failure).to match [:duplicate, have_attributes(id: other.id)]
    end

    it "allows a point that rounds to a different value" do
      # This rounds to -37.8135.
      result = update.call(input.merge(lat: "-37.81349", lng: "144.9631"), cafe_id: cafe.id)

      expect(result).to be_success
    end

    it "does not count the cafe itself" do
      result = update.call(input.merge(lat: "-37.81355", lng: "144.9631"), cafe_id: other.id)

      expect(result).to be_success
    end

    # The index covers only open cafes.
    it "allows it when the other cafe is closed" do
      cafes.by_pk(other.id).update(closed_at: Time.now)

      result = update.call(input.merge(lat: "-37.81355", lng: "144.9631"), cafe_id: cafe.id)

      expect(result).to be_success
    end

    it "allows it for a closed cafe" do
      closed = factory[:cafe, name: "Proud Mary", lat:, lng:, closed_at: Time.now]

      result = update.call(input.merge(lat: "-37.81355", lng: "144.9631"), cafe_id: closed.id)

      expect(result).to be_success
    end
  end

  it "raises for an unknown cafe" do
    expect { update.call(input, cafe_id: 0) }.to raise_error(ROM::TupleCountMismatchError)
  end
end
