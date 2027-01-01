# frozen_string_literal: true

module Classic
  class Slice < Hanami::Slice
    # This slice has its own source relations on the separate `:classic` gateway (see `relations/`),
    # so it cannot use `config.db.import_from_parent`: that would replace its own ROM container with
    # the app's. Instead, import the destination relations from the app's container. They run on the
    # app database, and appear here as "app.relations.cafes" and so on.
    import keys: %w[
      relations.cafes
      relations.users
      relations.entries
      relations.reckons
    ], from: Hanami.app.container, as: :app
  end
end
