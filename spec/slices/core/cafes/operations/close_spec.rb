# frozen_string_literal: true

RSpec.describe Core::Cafes::Operations::Close, :db do
  subject(:close) { Core::Slice["cafes.operations.close"] }

  it "keeps the time that a closed cafe closed" do
    cafe = factory[:cafe, closed_at: Time.new(2026, 3, 2, 9)]

    closed = close.call(cafe_id: cafe.id).value!

    expect(closed.closed_at).to eq Time.new(2026, 3, 2, 9)
  end
end
