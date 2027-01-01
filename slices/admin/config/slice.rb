# frozen_string_literal: true

module Admin
  # The admin area, at `/admin`. Only admins can use it.
  #
  # A user is an admin when their `admin` column is true. See the README for how to make a user an
  # admin.
  #
  # Writes in this slice go through operations from `core` to preserve consistent domain logic.
  class Slice < Hanami::Slice
    # Use the app's relations (see `app/relations/`). This slice has its own repos and structs.
    config.db.import_from_parent = true

    # Import only the `core` components that this slice uses.
    import keys: %w[
      cafes.find_duplicates
      cafes.operations.close
      cafes.operations.delete
      cafes.operations.merge
      cafes.operations.reopen
      cafes.operations.update
      entries.operations.remove
    ], from: :core
  end
end
