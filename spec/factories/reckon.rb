# frozen_string_literal: true

Test::Factories.define(:reckon) do |f|
  f.association :user
  f.association :cafe
  f.value { "recommend" }
  f.created_at { Time.now }
end
