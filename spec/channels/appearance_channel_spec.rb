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
end
