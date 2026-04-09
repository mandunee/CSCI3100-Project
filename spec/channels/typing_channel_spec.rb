require 'rails_helper'

RSpec.describe TypingChannel, type: :channel do
  let(:college) { College.create!(name: "Testing College") }
  let(:seller) { User.create!(first_name: "Seller", last_name: "One", email: "seller1@example.com", password: "password", college: college) }
  let(:buyer) { User.create!(first_name: "Buyer", last_name: "One", email: "buyer1@example.com", password: "password", college: college) }
  let(:outsider) { User.create!(first_name: "Out", last_name: "Sider", email: "outsider@example.com", password: "password", college: college) }
  let(:item) { Item.create!(title: "Desk", description: "Wooden", price: 100, state: "Good", user: seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }

  before do
    stub_connection current_user: buyer
  end

  it "subscribes and streams from the typing stream for the room" do
    subscribe(chat_room_id: chat_room.id)

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_from("typing_room_#{chat_room.id}")
  end

  it "rejects subscription for unauthorized users" do
    stub_connection current_user: outsider
    subscribe(chat_room_id: chat_room.id)

    expect(subscription).to be_rejected
  end

  it "broadcasts typing start to the room stream" do
    subscribe(chat_room_id: chat_room.id)

    expect(ActionCable.server).to receive(:broadcast).with(
      "typing_room_#{chat_room.id}",
      hash_including(typing: true, user_id: buyer.id, user_name: buyer.first_name)
    )

    perform :start_typing
  end

  it "broadcasts typing stop to the room stream" do
    subscribe(chat_room_id: chat_room.id)

    expect(ActionCable.server).to receive(:broadcast).with(
      "typing_room_#{chat_room.id}",
      hash_including(typing: false, user_id: buyer.id, user_name: buyer.first_name)
    )

    perform :stop_typing
  end
end
