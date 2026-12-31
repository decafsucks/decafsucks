# frozen_string_literal: true

require "open3"
require "rbconfig"

RSpec.describe "App slices" do
  # The classic slice needs its own database to boot fully, so this only prepares it, in a separate
  # process, and resolves the components it takes from the rest of the app.
  it "prepares the classic slice when asked for it, as the import task does" do
    script = <<~RUBY
      require "hanami/setup"
      Hanami.app.config.slices = nil
      require "hanami/prepare"
      Classic::Slice["app.relations.cafes"]
      Classic::Import
      print Core::Cafes::Dmetaphone.of("Atlas")
    RUBY

    output, status = Open3.capture2e(
      RbConfig.ruby, "-e", script,
      chdir: Hanami.app.root.to_s
    )

    expect(status).to be_success, output
    expect(output).to end_with("ATLS")
  end
end
