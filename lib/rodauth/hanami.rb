# frozen_string_literal: true

require "rodauth"

# The Hanami integration feature for Rodauth.
#
# Allows Rodauth templates to be copied into your app and be rendered through a Hanami::View class.
# Templates are searched for under `templates/authentication_app/` (this may later become
# configurable).
#
# Must be configured with a `hanami_view_class`, containing a proc that returns the view class.
#
# @example
#   # Inside a `plugin :rodauth` block
#   enable :hanami
#   hanami_view_class -> { MyApp::View }
#
# Page templates get the page title as a `title` local. Set it with Rodauth's `*_page_title`
# settings. Rodauth renders some page templates inside other pages too (such as the reset password
# request form after a failed login). There, `title` is `nil`.
#
# @example
#   <h1><%= title %></h1>
#
# The layout and the page templates also get Rodauth's flash as a `flash` local, in place of the
# view context's `flash`. Rodauth sets messages for the current page with `flash.now`, which only
# Roda's flash holds. Reading Roda's flash also lets Roda clear a message once it has been shown.
Rodauth::Feature.define(:hanami) do
  auth_value_method :hanami_view_class, nil

  # Renders page templates with layout.
  def view(template, title)
    return super unless view_template?(template)

    layout_path = File.join(*[base_view.config.layouts_dir, base_view.config.layout].compact)
    view_rendering.template(layout_path, view_rendering.scope(rodauth: self, flash:)) {
      render_view_template(template, title:)
    }
  end

  # Renders templates without layout.
  def render(template)
    return super unless view_template?(template)

    render_view_template(template, title: nil)
  end

  private

  def render_view_template(template, title:)
    view_rendering.template(
      view_template_name(template),
      view_rendering.scope(rodauth: self, title:, flash:)
    )
  end

  def view_template?(template_name)
    view_rendering.renderer.send(
      :lookup,
      view_template_name(template_name),
      base_view.config.default_format
    )
  end

  def view_template_name(template_name)
    "authentication_app/#{template_name.tr("-", "_")}"
  end

  def view_rendering
    @view_rendering ||= base_view.rendering(
      format: base_view.config.default_format,
      context: view_context
    )
  end

  def view_context
    @view_context ||= begin
      action_request = Hanami::Action::Request.new(
        env: request.env,
        params: request.params,
        session_enabled: true
      )

      base_view.config.default_context.class.new(request: action_request)
    end
  end

  def base_view
    @base_view ||= Class.new(hanami_view_class.call).new
  end
end
