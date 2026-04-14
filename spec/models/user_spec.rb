require 'rails_helper'

RSpec.describe User, type: :model do
  let(:college) { College.create!(name: "New Asia College") }
  let(:xuesi_coords) { hostel_coordinates("Xuesi Hall") }
  let(:kuo_mou_coords) { hostel_coordinates("Kuo Mou Hall (High Block)") }
  let(:hostel) { Hostel.create!(name: "Xuesi Hall", college: college, latitude: xuesi_coords[:lat], longitude: xuesi_coords[:lng]) }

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

  it "is valid with an optional hostel" do
    user = User.new(
      first_name: "Bruce",
      last_name: "Lee",
      email: "bruce-hostel@example.com",
      password: "password123",
      college: college,
      hostel: hostel
    )

    expect(user).to be_valid
  end

  it "is invalid when hostel belongs to a different college" do
    other_college = College.create!(name: "Shaw College")
    other_hostel = Hostel.create!(
      name: "Kuo Mou Hall (High Block)",
      college: other_college,
      latitude: kuo_mou_coords[:lat],
      longitude: kuo_mou_coords[:lng]
    )

    user = User.new(
      first_name: "Bruce",
      last_name: "Lee",
      email: "bruce-mismatch@example.com",
      password: "password123",
      college: college,
      hostel: other_hostel
    )

    expect(user).not_to be_valid
    expect(user.errors[:hostel]).to include("must belong to your college or be a university accommodation")
  end
  
  it "is invalid without a first name" do
    user = User.new(last_name: "Lee", email: "bruce@example.com", password: "password123", college: college)
    expect(user).not_to be_valid
  end

  it "is invalid when first or last name is too long" do
    too_long_name = "N" * (User::NAME_MAX_LENGTH + 1)

    user = User.new(
      first_name: too_long_name,
      last_name: too_long_name,
      email: "longname@example.com",
      password: "password123",
      college: college
    )

    expect(user).not_to be_valid
    expect(user.errors[:first_name]).to include("is too long (maximum is #{User::NAME_MAX_LENGTH} characters)")
    expect(user.errors[:last_name]).to include("is too long (maximum is #{User::NAME_MAX_LENGTH} characters)")
  end

  it "is invalid when email is too long" do
    local_part = "e" * 250
    too_long_email = "#{local_part}@a.com"

    user = User.new(
      first_name: "Bruce",
      last_name: "Lee",
      email: too_long_email,
      password: "password123",
      college: college
    )

    expect(user).not_to be_valid
    expect(user.errors[:email]).to include("is too long (maximum is #{User::EMAIL_MAX_LENGTH} characters)")
  end
end
