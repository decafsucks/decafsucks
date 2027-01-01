# frozen_string_literal: true

namespace :classic do
  desc "Import the legacy decafsucks_classic database into the app database"
  task :import do
    # Quieten the SQL logging so the import summary isn't buried under thousands of INSERTs.
    ENV["HANAMI_LOG_LEVEL"] ||= "info"

    # Load every slice. The app leaves out `classic` by default (see `config/app.rb`).
    require "hanami/setup"
    Hanami.app.config.slices = nil
    require "hanami/prepare"

    report = Classic::Slice["import"].call

    puts "Imported the classic database:"
    puts report
  end
end
