# frozen_string_literal: true

Test::Factories.define(:entry) do |f|
  f.association :user
  f.association :cafe
  f.note { fake(:hipster, :paragraph) }
  f.visited_on { Date.today }
  f.created_at { Time.now }
end
