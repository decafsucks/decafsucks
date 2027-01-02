# auto_register: false
# frozen_string_literal: true

module Decafsucks
  module Actions
    # Error pages for the actions of a web slice. Each page is a view, so it has the slice's own
    # layout.
    #
    # The action class that includes this must have a `bad_request_view` and a `not_found_view`. The
    # app's base slice actions gets these views from its own `Deps` (see {Main::Action} and
    # {Admin::Action}).
    #
    # Including this also shows the 404 page when a repo `get_*` method finds no record.
    module ErrorPages
      def self.included(action_class)
        super

        action_class.handle_exception ROM::TupleCountMismatchError => :handle_not_found
      end

      private

      # Stops the action, and responds with the error page for the status.
      #
      # A plain `halt 400` responds with only the text "Bad Request". Use this method when the
      # visitor should see a full page.
      #
      # It takes the response, because the response renders the view for the current request. Hanami
      # uses one action instance for all requests, so the action cannot keep the response itself.
      #
      # It works in `handle`, in a `before` callback, and in an exception handler. Hanami catches
      # the halt in each of these places.
      #
      # @example
      #   halt_error(400, response:) unless request.params.valid?
      #
      # @param status [Integer] 400 or 404
      # @param response [Hanami::Action::Response]
      #
      # @raise [KeyError] for any other status
      def halt_error(status, response:)
        view = {400 => bad_request_view, 404 => not_found_view}.fetch(status)

        halt status, response.render(view)
      end

      def handle_not_found(_request, response, _exception) = halt_error(404, response:)
    end
  end
end
