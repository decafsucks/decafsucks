# Sample data
#
# This writes straight to the app's relations (see `app/relations/`), so it can set up records that
# no `core` operation creates, such as a user without an account.

app = Hanami.app

account_statuses_table = app["db.gateway"].connection[:account_statuses]
unless account_statuses_table.to_a.any?
  account_statuses_table.multi_insert(
    [
      {id: 1, name: "Unverified"},
      {id: 2, name: "Verified"},
      {id: 3, name: "Closed"}
    ]
  )
end

return unless Hanami.env == :development

cafe_id = app["relations.cafes"].insert(
  name: "Atlas",
  name_dmetaphone: Core::Cafes::Dmetaphone.of("Atlas"),
  address: "33 Hibberson St, Gungahlin ACT 2912, Australia",
  lat: -35.18531000,
  lng: 149.13362100,
  created_at: Time.now
)

user_id = app["relations.users"].insert(
  name: "Sample Drinker",
  created_at: Time.now
)

app["relations.entries"].insert(
  user_id: user_id,
  cafe_id: cafe_id,
  note: "Reliable oat flat white.",
  visited_on: Time.now.to_date,
  created_at: Time.now
)

app["relations.reckons"].insert(
  user_id: user_id,
  cafe_id: cafe_id,
  value: "recommend",
  created_at: Time.now
)
