# frozen_string_literal: true

module Main
  # The public web side: pages, forms, and authentication.
  #
  # This slice changes cafes, entries, and reckons only through the operations in `core`.
  class Slice < Hanami::Slice
    # Use the app's relations (see `app/relations/`). This slice has its own repos and structs.
    config.db.import_from_parent = true

    # Import only the `core` components that this slice uses. Some `core` components are only for
    # the `admin` slice. `spec/slices/main/slice_spec.rb` checks that this slice cannot resolve them.
    import keys: %w[
      cafes.locate
      cafes.find_matches
      reckons.operations.update
      entries.operations.create
      entries.operations.create_with_cafe
      entries.operations.update
      entries.operations.delete
    ], from: :core
    import keys: ["locate"], from: :geocoding
  end
end
