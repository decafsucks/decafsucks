# frozen_string_literal: true

RSpec.describe "Users / Public profile", :web, :db do
  specify "A profile shows the user's name, their log, and the cafes they recommend, or that there are none" do
    jane = factory[:user, name: "Jane Bean"]
    seven_seeds = factory[:cafe, name: "Seven Seeds"]
    proud_mary = factory[:cafe, name: "Proud Mary", closed_at: Time.now]
    factory[:entry, user_id: jane.id, cafe_id: seven_seeds.id, note: "Excellent pour over.", visited_on: nil, created_at: Time.new(2024, 2, 1, 9)]
    factory[:entry, note: "Someone else's entry"]
    factory[:reckon, user_id: jane.id, cafe_id: proud_mary.id]
    factory[:reckon, user_id: jane.id, cafe_id: seven_seeds.id]
    factory[:reckon, user_id: jane.id, cafe_id: factory[:cafe, name: "Avoided"].id, value: "avoid"]
    factory[:reckon, cafe_id: factory[:cafe, name: "Recommended by someone else"].id]

    visit "/users/#{jane.id}"

    expect(page).to have_css("h1", text: "Jane Bean")
    email = Main::Slice["relations.accounts"].by_pk(jane.account_id).one[:email]
    expect(page).to have_no_content(email)

    within(:test_id, "log") do
      expect(page).to have_link("Seven Seeds", href: "/cafes/#{seven_seeds.id}")
      expect(page).to have_content("Excellent pour over.")
      expect(page).to have_content("Logged 1 February 2024 · 👍 Recommend")
      expect(page).to have_no_content("Someone else's entry")
    end

    within(:test_id, "recommended-cafes") do
      expect(all(:test_id, "recommended-cafe").map(&:text)).to eq ["Proud Mary (closed)", "Seven Seeds"]
    end

    visit "/users/#{factory[:user].id}"

    expect(page).to have_content("No entries yet.")
    expect(page).to have_content("None yet.")
  end

  specify "Entries with no note get one short line, and a run of them for one cafe shares a line" do
    jane = factory[:user, name: "Jane Bean"]
    atlas = factory[:cafe, name: "Atlas"]
    lido = factory[:cafe, name: "Lido"]
    factory[:entry, user_id: jane.id, cafe_id: lido.id, note: nil, visited_on: Date.new(2024, 3, 9)]
    [1, 2, 5].each { |day| factory[:entry, user_id: jane.id, cafe_id: atlas.id, note: nil, visited_on: Date.new(2024, 3, day)] }
    factory[:entry, user_id: jane.id, cafe_id: atlas.id, note: "Good batch brew.", visited_on: Date.new(2024, 2, 1)]

    visit "/users/#{jane.id}"

    within(:test_id, "log") do
      expect(all(:test_id, "log-item").map { _1.text.split.join(" ") }).to eq [
        "9 March 2024 · Lido",
        "Atlas · 3 visits, last 5 March 2024",
        "Atlas Good batch brew. Visited 1 February 2024"
      ]
    end
  end

  specify "Entry authors link to their profiles from the cafe page and the home page" do
    jane = factory[:user, name: "Jane Bean"]
    cafe = factory[:cafe]
    factory[:entry, user_id: jane.id, cafe_id: cafe.id]

    visit "/cafes/#{cafe.id}"
    click_on "Jane Bean"
    expect(page).to have_current_path("/users/#{jane.id}")

    visit "/"
    expect(page).to have_link("Jane Bean", href: "/users/#{jane.id}")
  end

  specify "An unknown user gives a 404 page" do
    visit "/users/0"

    expect(page.status_code).to eq 404
  end
end
