# require_with_metadata: true
# frozen_string_literal: true

require_relative "db/cleaning"
require_relative "db/factories"
require_relative "db/query_count"

RSpec.configure do |config|
  config.include Test::DB::QueryCount, :db

  # Give each spec the factory helper for its slice (from its path under `spec/slices/`), or for the
  # app if it is outside a slice's spec directory.
  config.define_derived_metadata(db: true) do |metadata|
    slice_name = metadata[:absolute_file_path][%r{/spec/slices/([^/]+)/}, 1]
    metadata[:factory] = slice_name&.to_sym || :app
  end

  Hanami.app.slices.each do |slice|
    config.include(Test::DB::FactoryHelper.new(slice), factory: slice.slice_name.to_sym)
  end
  config.include(Test::DB::FactoryHelper.new(Hanami.app), factory: :app)

  # Mark feature specs as requiring db setup
  config.define_derived_metadata(type: :feature) do |metadata|
    metadata[:db] = true
  end
end
