# auto_register: false
# frozen_string_literal: true

require "faraday"

module Geocoding
  module Services
    # The interface for a geocoding service. Each adapter in `Services` subclasses this.
    #
    # An adapter implements two methods:
    #
    # - `search(query)` finds places that match an address or place name.
    # - `reverse(lat, lng)` finds the places at a point.
    #
    # Both return an array of `Geocoding::Result`. The array is empty when no place matches, because
    # "no match" is a valid answer. Both raise `Services::Error` when the service cannot give an
    # answer: a network error, a timeout, an error response, or a body in an unknown format.
    # `Geocoding::Search` relies on this difference to decide when to try the next service.
    #
    # Adapters take their base URL as an argument, so that they work with self-hosted instances.
    class Service
      # Seconds to wait for a connection, and for a whole response. These are short, because
      # `Search` can try another service when one is slow.
      OPEN_TIMEOUT = 2
      TIMEOUT = 4

      # @param url [String] base URL for the service's API
      # @param user_agent [String] names the app to the service
      # @param adapter [Array] Faraday adapter name and arguments, for using a test adapter
      def initialize(url:, user_agent:, adapter: [Faraday.default_adapter])
        @url = url
        @user_agent = user_agent
        @adapter = adapter
      end

      # The service's name, as used in results and in logs.
      def name = raise NoMethodError, "#{self.class} must define #name"

      # @return [Array<Result>]
      # @raise [Services::Error]
      def search(query) = raise NoMethodError, "#{self.class} must define #search"

      # @return [Array<Result>]
      # @raise [Services::Error]
      def reverse(lat, lng) = raise NoMethodError, "#{self.class} must define #reverse"

      private

      # Makes a GET request with the given params, plus the service's `default_params`.
      #
      # @raise [Services::Error] if the request fails or its body is not valid JSON
      def get(path, params)
        connection.get(path, default_params.merge(params))
      rescue Faraday::Error => exception
        raise Error, "#{name} request failed: #{exception.message}"
      end

      # Params to send with every request.
      def default_params = {}

      # Writes a latitude or longitude as a plain decimal for a request. Ruby writes a `BigDecimal`,
      # and a very small `Float`, in scientific notation ("-0.338568e2"), which services do not
      # read. Seven decimal places is about a centimetre.
      def coordinate(value) = format("%.7f", value)

      def failed(response)
        Error.new("#{name} responded with status #{response.status}")
      end

      def connection
        @connection ||= Faraday.new(
          url: @url,
          headers: {"User-Agent" => @user_agent},
          request: {open_timeout: OPEN_TIMEOUT, timeout: TIMEOUT}
        ) { |f|
          f.response :json
          f.adapter(*@adapter)
        }
      end
    end
  end
end
