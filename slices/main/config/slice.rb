# frozen_string_literal: true

module Main
  # The public web side: pages, forms, and authentication.
  #
  # This slice changes cafes, entries, and reckons only through the operations in `core`.
  class Slice < Hanami::Slice
    # Use the app's relations (see `app/relations/`). This slice has its own repos and structs.
    config.db.import_from_parent = true

    import from: :core
    import keys: ["locate"], from: :geocoding
  end
end
