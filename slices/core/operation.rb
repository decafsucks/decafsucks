# frozen_string_literal: true

module Core
  # Operations look up a record by its id with a repo's `get_*` method, which raises
  # `ROM::TupleCountMismatchError` for an unknown id. No caller does anything with that but show
  # "not found", so it is not a failure value. A search that finds nothing is an answer, and that
  # stays a failure, such as `Failure[:not_found]` from {Cafes::Locate}.
  class Operation < Decafsucks::Operation
    private

    # Validates input with a contract. Returns `Success(attributes)`, or `Failure[:invalid, errors]`
    # where the errors are a plain hash of messages by field.
    #
    # Messages that are not about one field are under `:base`. dry-validation gives them a nil key.
    def validate(contract, input)
      validation = contract.call(input)

      if validation.success?
        Success(validation.to_h)
      else
        Failure[:invalid, validation.errors.to_h.transform_keys { _1 || :base }]
      end
    end
  end
end
