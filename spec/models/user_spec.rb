require 'rails_helper'

RSpec.describe User, type: :model do
  let(:college) { College.create!(name: "New Asia College") }

  it "is valid with valid attributes" do
    user = User.new(
      first_name: "Bruce",
      last_name: "Lee",
      email: "bruce@example.com",
      password: "password123",
      college: college
    )
    expect(user).to be_valid
  end

  it "is invalid without a college (Tenant boundary)" do
    user = User.new(
      first_name: "Bruce",
      last_name: "Lee",
      email: "bruce@example.com",
      password: "password123"
    )
    expect(user).not_to be_valid
  end
  
  it "is invalid without a first name" do
    user = User.new(last_name: "Lee", email: "bruce@example.com", password: "password123", college: college)
    expect(user).not_to be_valid
  end
end
