# frozen_string_literal: true

module Core
  module Entries
    # Input for an entry for a known cafe.
    #
    # An entry needs a date or a note. It can have both. A blank note is no note, so it comes out
    # of the contract as nil.
    #
    # `reckon` is optional. When it is there, it is the person's new reckon on the cafe, or nil to
    # remove the reckon. The operations save it with {Reckons::Operations::Update}, not with the entry.
    # An empty reckon comes out as nil.
    class Contract < Decafsucks::Contract
      params do
        optional(:visited_on).maybe(:date)
        optional(:note).maybe(Decafsucks::Types::OptionalText)
        optional(:reckon).maybe(Decafsucks::Types::ReckonValue)
      end

      rule(:note) do
        key.failure("must be filled when there is no date") if values[:visited_on].nil? && value.nil?
      end
    end
  end
end
