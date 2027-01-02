# frozen_string_literal: true

module Core
  # The domain rules that more than one slice needs, and each write that must uphold such a rule.
  #
  # A slice can make its own writes for things that only it does. A write belongs here when a second
  # slice needs it, or when it touches a rule this slice guards, such as a cafe's phonetic key,
  # whether a cafe is open, or the duplicate check.
  #
  # For the same reason, it exports three reads besides its operations: `cafes.locate` (the point
  # and the address for a new cafe), `cafes.find_matches` (existing cafes with a similar name
  # nearby), and `cafes.find_duplicates` (the cafes that may be the same as an existing cafe).
  class Slice < Hanami::Slice
    # Use the app's relations (see `app/relations/`). This slice has its own repos and structs.
    config.db.import_from_parent = true

    import keys: ["locate"], from: :geocoding

    export %w[
      cafes.locate
      cafes.find_matches
      cafes.find_duplicates
      cafes.operations.update
      cafes.operations.close
      cafes.operations.reopen
      cafes.operations.merge
      cafes.operations.delete
      reckons.operations.update
      entries.operations.create
      entries.operations.create_with_cafe
      entries.operations.update
      entries.operations.delete
      entries.operations.remove
    ]
  end
end
