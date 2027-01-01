# frozen_string_literal: true

module Test
  module JS
    module Helpers
      # Clicks a point in an element, measured in pixels from its top left corner, with the
      # browser's mouse. In this Cuprite version, Capybara's `element.click(x:, y:)` sent no click
      # event to a Leaflet map at all, so map specs use this.
      def click_at(element, x:, y:)
        page.scroll_to(element, align: :center)
        rect = page.evaluate_script("arguments[0].getBoundingClientRect().toJSON()", element)
        page.driver.browser.mouse.click(x: rect["left"] + x, y: rect["top"] + y)
      end

      # Drags an element by a number of pixels with the browser's mouse: press on its centre, move in
      # small steps, then release. Leaflet starts a drag only after the mouse moves while pressed.
      def drag_by(element, x:, y:)
        page.scroll_to(element, align: :center)
        rect = page.evaluate_script("arguments[0].getBoundingClientRect().toJSON()", element)
        from_x = rect["left"] + rect["width"] / 2
        from_y = rect["top"] + rect["height"] / 2

        mouse = page.driver.browser.mouse
        mouse.move(x: from_x, y: from_y)
        mouse.down
        mouse.move(x: from_x + x, y: from_y + y, steps: 10)
        mouse.up
      end

      # Lets the page use the browser's location, and sets that location, through the Chrome
      # DevTools Protocol. Call it after the first `visit`, so the app's server is running.
      def allow_location(lat, lng)
        browser = page.driver.browser
        # Cuprite opens each session's pages in their own browser context, so grant it there.
        browser.command(
          "Browser.grantPermissions",
          permissions: ["geolocation"],
          origin: Capybara.current_session.server.base_url,
          browserContextId: browser.page.context_id
        )
        browser.page.command("Emulation.setGeolocationOverride", latitude: lat, longitude: lng, accuracy: 10)
      end
    end
  end
end
