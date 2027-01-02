# Decaf Sucks

<!-- [![Buildkite build status](https://img.shields.io/buildkite/20f6a2f15ca22d9ff497d9419ae8192fcbdf8d74a7205a5565?logo=buildkite&logoColor=white)](https://buildkite.com/timriley/decafsucks) -->
[![ci](https://github.com/decafsucks/decafsucks/actions/workflows/ci.yml/badge.svg)](https://github.com/decafsucks/decafsucks/actions/workflows/ci.yml)

Decaf Sucks was once a thriving little cafe review app and community.

We’re going to rebuild it as an open source Hanami app. Watch this space!

## Setup

Install Ruby & Node using [Mise](https://mise.jdx.dev/):

```shell
mise install
```

Run Postgres via Docker Compose:

```shell
docker compose up -d
```

Setup the app:

```
bin/setup
```

Then run the app:

```
bin/dev
```

Open [localhost:2300](http://localhost:2300) to see the app, and [localhost:8025](http://localhost:8025) to inspect emails.

## Admin area

The admin area is at [localhost:2300/admin](http://localhost:2300/admin). Only admins can use it. No screen makes a user an admin. To make one, open the console with `bundle exec hanami console`, then run this with the user's email:

```ruby
accounts = app["relations.accounts"].where(email: "jane@example.com").select(:id)
app["relations.users"].where(account_id: accounts.dataset).update(admin: true)
```

## Specs

Compile the assets first, because the browser specs load them:

```shell
bundle exec rake tailwind:compile && bundle exec hanami assets compile
```

Then run the specs:

```shell
bundle exec rspec
```

Specs tagged `:js` run in headless Chrome, so you need Chrome installed.
