# require_with_metadata: true
# frozen_string_literal: true

require "capybara/rspec"
require_relative "web/matchers"
require_relative "web/helpers"
require_relative "web/selectors"

Capybara.app = Hanami.app
Capybara.server = :puma, {Silent: true}

RSpec.configure do |config|
  config.include Capybara::DSL, Capybara::RSpecMatchers, :web
  config.include Test::Web::Helpers, :web
end
