require "rails_helper"

RSpec.describe WeeklyDigestJob, type: :job do
  let(:college) { College.create!(name: "New Asia College") }
  let(:second_college) { College.create!(name: "Shaw College") }

  let(:user_with_listing) do
    User.create!(
      email: "listing@example.com",
      password: "password",
      first_name: "Listing",
      last_name: "User",
      college: college
    )
  end

  let(:user_with_unread) do
    User.create!(
      email: "unread@example.com",
      password: "password",
      first_name: "Unread",
      last_name: "User",
      college: college
    )
  end

  let(:user_with_new_college_items) do
    User.create!(
      email: "college@example.com",
      password: "password",
      first_name: "College",
      last_name: "User",
      college: college
    )
  end

  let(:user_without_content) do
    User.create!(
      email: "empty@example.com",
      password: "password",
      first_name: "Empty",
      last_name: "User",
      college: college
    )
  end

  let(:user_with_college_feed_only) do
    User.create!(
      email: "college-feed@example.com",
      password: "password",
      first_name: "CollegeFeed",
      last_name: "User",
      college: second_college
    )
  end

  before do
    Item.create!(
      title: "Own Listing",
      description: "User has listing",
      price: 100,
      state: "Good",
      status: "Available",
      user: user_with_listing,
      college: college
    )

    seller = User.create!(
      email: "seller-for-unread@example.com",
      password: "password",
      first_name: "Seller",
      last_name: "Unread",
      college: college
    )

    unread_item = Item.create!(
      title: "Unread Room Item",
      description: "Unread trigger",
      price: 50,
      state: "Good",
      status: "Available",
      user: seller,
      college: college
    )

    ChatRoom.create!(
      item: unread_item,
      buyer: user_with_unread,
      seller: seller,
      unread_count_buyer: 1
    )

    poster = User.create!(
      email: "poster@example.com",
      password: "password",
      first_name: "Poster",
      last_name: "User",
      college: college
    )

    Item.create!(
      title: "Fresh College Item",
      description: "Recent listing",
      price: 160,
      state: "Like New",
      status: "Available",
      user: poster,
      college: college,
      created_at: 1.day.ago
    )

    feed_poster = User.create!(
      email: "feed-poster@example.com",
      password: "password",
      first_name: "Feed",
      last_name: "Poster",
      college: second_college
    )

    Item.create!(
      title: "Second College Fresh Item",
      description: "Triggers college feed only",
      price: 77,
      state: "Good",
      status: "Available",
      user: feed_poster,
      college: second_college,
      created_at: 2.days.ago
    )

    user_with_college_feed_only
  end

  it "sends digest only to users with digest-worthy content" do
    delivery = instance_double(ActionMailer::MessageDelivery, deliver_now: true)
    allow(DigestMailer).to receive(:weekly_digest).and_return(delivery)

    described_class.perform_now

    expect(DigestMailer).to have_received(:weekly_digest).with(user_with_listing)
    expect(DigestMailer).to have_received(:weekly_digest).with(user_with_unread)
    expect(DigestMailer).to have_received(:weekly_digest).with(user_with_college_feed_only)
    expect(DigestMailer).not_to have_received(:weekly_digest).with(user_without_content)
  end
end
