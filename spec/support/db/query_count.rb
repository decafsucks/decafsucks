# frozen_string_literal: true

require "logger"
require "stringio"

module Test
  module DB
    module QueryCount
      # Returns the number of SQL queries that the block runs.
      def count_queries
        log = StringIO.new
        db = Hanami.app["db.gateway"].connection
        db.loggers << Logger.new(log)
        yield
        # Each logged query starts a line with its severity, such as "I, [".
        log.string.scan(/^[A-Z], \[/).length
      ensure
        db&.loggers&.pop
      end
    end
  end
end
