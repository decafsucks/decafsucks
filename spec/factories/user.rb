# frozen_string_literal: true

Test::Factories.define(:user) do |f|
  f.association(:account)
  f.name { fake(:name, :name) }
  f.created_at { Time.now }
end
