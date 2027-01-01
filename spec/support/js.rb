# require_with_metadata: true
# frozen_string_literal: true

require "capybara/rspec"
require "capybara/cuprite"
require_relative "js/helpers"

# Specs tagged `:js` run in headless Chrome through Cuprite. All other specs use Capybara's default
# rack_test driver. Tag a browser spec with `:web` too, for the Capybara helpers.
#
# The app runs in a Puma server in this process (see `web.rb`), so container stubs, such as a stub
# for the geocoder, work in these specs too.
module Test
  module JS
    # The app's own server. See `Capybara.server` in `web.rb`.
    LOCAL_URL = %r{\Ahttp://(127\.0\.0\.1|localhost)(:\d+)?/}

    # Requests in the browser's traffic that went to another host and were not blocked.
    def self.requests_out(traffic)
      traffic.reject { |exchange|
        url = exchange.url
        url.nil? || url.match?(LOCAL_URL) || url.start_with?("data:", "blob:") || exchange.blocked?
      }.map(&:url)
    end
  end
end

Capybara.register_driver(:cuprite) do |app|
  Capybara::Cuprite::Driver.new(
    app,
    window_size: [1280, 900],
    # Fail the spec on a JavaScript error in the page.
    js_errors: true,
    # Allow only requests to the app's own server. Chrome aborts all others, so no request leaves
    # the machine: no map tiles, and no geocoder.
    url_whitelist: [Test::JS::LOCAL_URL],
    # Allow time for Chrome to start on a slow CI machine.
    process_timeout: 20,
    # Chrome's sandbox often cannot start on hosted CI machines. Keep it everywhere else.
    browser_options: ENV["CI"] ? {"no-sandbox" => nil} : {},
    headless: !ENV.key?("HEADFUL")
  )
end

Capybara.javascript_driver = :cuprite

RSpec.configure do |config|
  config.include Test::JS::Helpers, :js

  # `capybara/rspec` switches to the JavaScript driver in a `before` hook. This file loads when the
  # first `:js` example is defined, which is after its group's own `before` hooks, so RSpec adds
  # that hook after them, and a group's `before` (such as signing in) would run with rack_test. A
  # prepended hook runs first.
  config.prepend_before(:each, :js) do
    Capybara.current_driver = Capybara.javascript_driver
  end

  # Proves that the allow list above works: fail any browser spec that sent a request elsewhere.
  config.after(:each, :js) do
    expect(Test::JS.requests_out(page.driver.browser.network.traffic)).to eq []
  end
end
