# frozen_string_literal: true

# Finds the element with a `data-testid`, as in `find(:test_id, "note")`. Specs find parts of a page
# by these, not by its tags or classes, so that a change of markup does not break them.
Capybara.add_selector(:test_id) do
  css { |id| %([data-testid="#{id}"]) }
end
