# frozen_string_literal: true

require "bcrypt"

# Make password hashes with the lowest cost that BCrypt allows. A hash at the default cost takes
# about a quarter of a second, and most specs make at least one account.
BCrypt::Engine.cost = BCrypt::Engine::MIN_COST
