# frozen_string_literal: true

RSpec.describe Core::Entries::Operations::CreateWithCafe, :db, :container_stubs do
  subject(:create_entry) { Core::Slice["entries.operations.create_with_cafe"] }

  let(:user) { factory[:user] }

  let(:input) {
    {
      cafe_name: "Seven Seeds",
      cafe_place: "123 Smith St, Melbourne",
      note: "Excellent single origin pour over.",
      reckon: "recommend"
    }
  }

  let(:place) {
    Geocoding::Result.new(
      provider: "location_iq",
      display_name: "123 Smith St, Melbourne VIC 3000, Australia",
      lat: "-37.8136",
      lng: "144.9631",
      precision: "exact"
    )
  }

  let(:at_pin) {
    Geocoding::Result.new(
      provider: "location_iq", display_name: "9 Lygon St", lat: "-37.8", lng: "144.97",
      street: "Lygon Street", locality: "Carlton", region: "Victoria"
    )
  }

  # The geocoding slice's entry. The cafe's location rules in `cafes.locate` run for real.
  let(:geocoder) { instance_double(Geocoding::Locate, call: Success(place), at: Success(at_pin)) }

  let(:cafes) { Core::Slice["relations.cafes"] }

  before do
    Core::Slice.container.stub("geocoding.locate", geocoder)
  end

  # The operation's `transaction` opens a transaction on the slice's default ROM gateway. These
  # specs count the transactions open on that gateway when the geocoder is called.
  describe "the order of geocoding and the transaction" do
    let(:gateway) { Core::Slice["db.rom"].gateways[:default] }
    let(:open_transactions) { [0] }
    let(:open_when_located) { [] }

    before do
      allow(gateway).to receive(:transaction).and_wrap_original do |original, **options, &block|
        open_transactions[0] += 1
        original.call(**options, &block)
      ensure
        open_transactions[0] -= 1
      end

      allow(geocoder).to receive(:call) do
        open_when_located << open_transactions[0]
        Success(place)
      end
      allow(geocoder).to receive(:at) do
        open_when_located << open_transactions[0]
        Success(at_pin)
      end
    end

    it "looks up the place, and the pin, before it opens the transaction" do
      create_entry.call(input.merge(cafe_lat: "-37.8", cafe_lng: "144.97"), user_id: user.id)

      expect(open_when_located).to eq [0, 0]
      expect(gateway).to have_received(:transaction).at_least(:once)
    end
  end

  context "when the entry cannot be created" do
    let(:failing_create) { instance_double(Core::Entries::Operations::Create) }

    before do
      Core::Slice.container.stub("entries.operations.create", failing_create)
    end

    it "leaves no new cafe behind after a failure" do
      allow(failing_create).to receive(:call).and_return(Failure[:invalid, {note: ["is too long"]}])

      result = create_entry.call(input, user_id: user.id)

      expect(result).to eq Failure[:invalid, {note: ["is too long"]}]
      expect(cafes.count).to eq 0
    end
  end
end
