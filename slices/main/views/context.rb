# auto_register: false
# frozen_string_literal: true

module Main
  module Views
    class Context < Hanami::View::Context
      include Deps[find_current_user: "auth.current_user"]

      # The tile source for maps: a Leaflet URL template and credit line (shown as HTML).
      MAP_TILES = {
        url: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
      }.freeze

      def signed_in?
        !current_user.nil?
      end

      def current_user
        find_current_user.call(request.env)
      end

      # Returns true if the user is the signed-in user.
      def current_user?(user)
        signed_in? && current_user.id == user.id
      end

      def rodauth
        request.env["rodauth"]
      end

      def map_tiles = MAP_TILES
    end
  end
end
