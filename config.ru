# frozen_string_literal: true

require "hanami/boot"

# This must go around the whole app, because Hanami puts its assets middleware outside any
# middleware from `config.middleware`.
use Decafsucks::Middleware::RevalidateAssets if Hanami.env?(:development)

run Hanami.app
