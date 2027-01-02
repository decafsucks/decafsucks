# frozen_string_literal: true

# The `main` slice imports an explicit list of `core` components (see `slices/main/config/slice.rb`).
# These specs check that the list leaves out the components that only the `admin` slice uses.
RSpec.describe Main::Slice do
  # The `core` components that only the `admin` slice imports. Add each new one here.
  admin_only_keys = %w[
    core.cafes.find_duplicates
    core.cafes.operations.close
    core.cafes.operations.delete
    core.cafes.operations.merge
    core.cafes.operations.reopen
    core.cafes.operations.update
    core.entries.operations.remove
  ]

  admin_only_keys.each do |key|
    it "cannot resolve #{key}" do
      expect(Admin::Slice.key?(key)).to be true
      expect(Main::Slice.key?(key)).to be false
    end
  end
end
