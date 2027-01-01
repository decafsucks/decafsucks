# frozen_string_literal: true

module Decafsucks
  class Routes < Hanami::Routes
    # Serves the authentication pages, such as "/sign-in" and "/sign-up".
    use Main::AuthenticationApp

    slice :main, at: "/" do
      root to: "home.show"

      get "/notes", to: "notes.index", as: :notes

      resources :cafes, only: %i[index show] do
        resources :entries, only: %i[new create]
        resource :reckon, only: %i[update]
      end

      resources :entries, only: %i[new create show edit update destroy]
      # The location panel on the entry form for a new cafe: an HTML fragment for its script.
      get "/entries/location", to: "entries.location", as: :entry_location

      resources :users, only: %i[show]
      resource :account, only: %i[show]
    end

    slice :admin, at: "/admin" do
      root to: "home.show"

      resources :cafes, only: %i[index show edit update] do
        resource :closure, only: %i[new create destroy]
        resource :merge, only: %i[new create]
        resource :deletion, only: %i[new create]
      end

      resources :entries, only: %i[index] do
        resource :removal, only: %i[new create]
      end
    end
  end
end
