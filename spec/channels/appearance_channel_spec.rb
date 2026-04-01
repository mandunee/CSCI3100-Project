require 'rails_helper'

RSpec.describe AppearanceChannel, type: :channel do
  let(:college) { College.create!(name: "Testing College") }
  let(:user) { User.create!(first_name: "Test", last_name: "User", email: "test@example.com", password: "password", college: college) }

  before do
    stub_connection current_user: user
  end

  it "successfully subscribes and marks user online" do
    expect(user.online).to be_falsey
    subscribe
    expect(subscription).to be_confirmed
    expect(user.reload.online).to be_truthy
  end

  it "marks user offline when unsubscribed" do
    subscribe
    expect(user.reload.online).to be_truthy

    unsubscribe
    expect(user.reload.online).to be_falsey
  end

  it "still marks user online when Redis is unavailable during subscribe" do
    allow_any_instance_of(AppearanceChannel).to receive(:redis_connection).and_raise(Redis::CannotConnectError)

    subscribe

    expect(subscription).to be_confirmed
    expect(user.reload.online).to be_truthy
  end

  it "still marks user offline when Redis is unavailable during unsubscribe" do
    subscribe
    expect(user.reload.online).to be_truthy

    allow_any_instance_of(AppearanceChannel).to receive(:redis_connection).and_raise(Redis::CannotConnectError)
    unsubscribe

    expect(user.reload.online).to be_falsey
  end
end
