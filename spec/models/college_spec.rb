require 'rails_helper'

RSpec.describe College, type: :model do
  it "is valid with a name" do
    college = College.new(name: "Chung Chi College")
    expect(college).to be_valid
  end

  it "is invalid without a name" do
    college = College.new(name: nil)
    expect(college).not_to be_valid
  end

  it "has many users" do
    expect(College.reflect_on_association(:users).macro).to eq(:has_many)
  end
end
