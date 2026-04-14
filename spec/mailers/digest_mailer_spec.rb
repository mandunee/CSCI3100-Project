require "rails_helper"

RSpec.describe DigestMailer, type: :mailer do
  let(:college) { College.create!(name: "Shaw College") }
  let(:user) do
    User.create!(
      email: "digest-user@example.com",
      password: "password",
      first_name: "Digest",
      last_name: "User",
      college: college
    )
  end
  let(:other_user) do
    User.create!(
      email: "digest-other@example.com",
      password: "password",
      first_name: "Other",
      last_name: "User",
      college: college
    )
  end

  before do
    listed_item = Item.create!(
      title: "Reserved Listing",
      description: "Reserved item",
      price: 120,
      state: "Good",
      status: "Reserved",
      reserved_at: 2.hours.from_now,
      user: user,
      college: college
    )

    stale_item = Item.create!(
      title: "Old Listing",
      description: "No inquiries yet",
      price: 88,
      state: "Good",
      status: "Available",
      user: user,
      college: college,
      created_at: 8.days.ago
    )

    buyer = User.create!(
      email: "digest-buyer@example.com",
      password: "password",
      first_name: "Buyer",
      last_name: "One",
      college: college
    )

    seller = User.create!(
      email: "digest-seller@example.com",
      password: "password",
      first_name: "Seller",
      last_name: "One",
      college: college
    )

    room_as_buyer = ChatRoom.create!(item: listed_item, buyer: user, seller: seller, unread_count_buyer: 2)
    room_as_seller = ChatRoom.create!(item: stale_item, buyer: buyer, seller: user, unread_count_seller: 1)

    Message.create!(chat_room: room_as_buyer, user: seller, content: "Buyer unread")
    Message.create!(chat_room: room_as_seller, user: buyer, content: "Seller unread")

    Item.create!(
      title: "New College Item",
      description: "Posted by other user",
      price: 200,
      state: "Like New",
      status: "Available",
      user: other_user,
      college: college,
      created_at: 2.days.ago
    )
  end

  it "renders digest email with unread, listings, and new college items sections" do
    mail = described_class.weekly_digest(user)

    expect(mail.to).to eq([user.email])
    expect(mail.subject).to eq("Your Weekly Marketplace Digest")
    expect(mail.body.encoded).to include("Messages waiting for you")
    expect(mail.body.encoded).to include("Your listings")
    expect(mail.body.encoded).to include("New listings in #{college.name}")
    expect(mail.body.encoded).to include("Reservation expires")
  end
end
