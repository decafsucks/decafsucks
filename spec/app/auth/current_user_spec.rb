# frozen_string_literal: true

RSpec.describe Decafsucks::Auth::CurrentUser, :db do
  subject(:current_user) { described_class.new(user_repo:) }

  let(:user_repo) { Hanami.app["repos.user_repo"] }

  let(:account) { factory[:account, email: "jane@example.com"] }
  let(:rodauth) { double(:rodauth, logged_in?: true, account_from_session: {id: account.id}, account_id: account.id) }
  let(:env) { {"rodauth" => rodauth} }

  it "returns the signed in user with their email, and looks them up once per request" do
    allow(user_repo).to receive(:find_for_account).and_call_original

    first = current_user.call(env)
    second = current_user.call(env)

    expect(first).to have_attributes(account_id: account.id, email: "jane@example.com")
    expect(second).to equal first
    expect(user_repo).to have_received(:find_for_account).once
  end

  it "returns nil when no one is signed in, and does not look again" do
    allow(rodauth).to receive(:logged_in?).and_return(false)
    allow(user_repo).to receive(:find_for_account)

    expect(current_user.call(env)).to be_nil
    expect(current_user.call(env)).to be_nil
    expect(rodauth).to have_received(:logged_in?).once
  end

  it "returns nil for a session whose account no longer exists" do
    allow(rodauth).to receive(:account_from_session).and_return(nil)

    expect(current_user.call(env)).to be_nil
  end
end
