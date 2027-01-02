# auto_register: false
# frozen_string_literal: true

module Admin
  # Every action in this slice requires a signed in admin.
  #
  # A visitor who is not signed in goes to the sign-in page, and comes back here after signing in.
  # A signed in user who is not an admin gets a 404 page (see `#require_admin`).
  class Action < Decafsucks::Action
    include Deps[
      bad_request_view: "views.errors.bad_request",
      not_found_view: "views.errors.not_found"
    ]

    include Decafsucks::Actions::Authentication
    include Decafsucks::Actions::ErrorPages

    before :require_admin

    private

    # Halts with the 404 page unless the signed in user is an admin.
    #
    # Shows the same page as ordinary public 404 errors in production, so as not to casually reveal
    # the presence of the admin area. It does not use `#halt_error`, because that page has the admin
    # layout.
    def require_admin(request, response)
      return if actor(request).user&.admin

      response.format = :html
      halt 404, PUBLIC_404_PATH.read
    end

    PUBLIC_404_PATH = Hanami.app.root.join("public", "404.html")
  end
end
