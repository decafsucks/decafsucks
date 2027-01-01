# auto_register: false
# frozen_string_literal: true

module Admin
  module Views
    module Parts
      # Wraps a hash of form error messages by field, such as an operation's
      # `Failure[:invalid, errors]`.
      class Errors < Admin::Views::Part
        # Returns the messages for a field, or an empty array.
        def on(field)
          Array(value[field.to_sym])
        end

        # Returns the messages that are not about a specific single field.
        def base
          on(:base)
        end
      end
    end
  end
end
