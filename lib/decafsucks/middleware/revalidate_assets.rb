# frozen_string_literal: true

module Decafsucks
  module Middleware
    # Tells the browser to check with the server before it reuses an asset. For development only
    # (see `config.ru`).
    #
    # In development, a new build of an asset keeps the same URL, and Hanami serves assets with no
    # `cache-control` header. A browser then decides for itself how long to keep an asset, and it
    # can show old CSS or JavaScript for many minutes after a new build.
    #
    # TODO: remove this when Hanami sends this header itself.
    class RevalidateAssets
      def initialize(app, path_prefix: Hanami.app.config.assets.path_prefix)
        @app = app
        @path_prefix = path_prefix
      end

      def call(env)
        status, headers, body = @app.call(env)
        headers["cache-control"] = "no-cache" if env["PATH_INFO"].start_with?(@path_prefix)

        [status, headers, body]
      end
    end
  end
end
