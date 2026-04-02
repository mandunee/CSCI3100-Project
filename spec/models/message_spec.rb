require 'rails_helper'

RSpec.describe Message, type: :model do
  it "belongs to a user and chat_room and requires content" do
    college = College.create!(name: "Test College")
    seller = User.create!(email: "seller@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    buyer = User.create!(email: "buyer@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college)
    item = Item.create!(title: "Mug", description: "Cup", price: 5.0, user: seller, college: college)
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)
    
    empty_message = Message.new(user: buyer, chat_room: chat_room, content: nil)
    expect(empty_message).not_to be_valid

    valid_message = Message.new(user: buyer, chat_room: chat_room, content: "Hello!")
    expect(valid_message).to be_valid
  end

  it "does not increment unread count when recipient is actively viewing the room" do
    college = College.create!(name: "View College")
    seller = User.create!(email: "seller_view@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    buyer = User.create!(email: "buyer_view@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college)
    item = Item.create!(title: "Lamp", description: "Desk lamp", price: 10, user: seller, college: college)
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)

    allow(ChatChannel).to receive(:user_viewing_room?).with(chat_room.id, seller.id).and_return(true)
    expect(chat_room).to receive(:mark_read_for!).with(seller)
    expect(chat_room).not_to receive(:increment_unread_for!)

    Message.create!(user: buyer, chat_room: chat_room, content: "Live message")
  end

  it "increments unread count when recipient is not actively viewing the room" do
    college = College.create!(name: "Unread College")
    seller = User.create!(email: "seller_unread@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    buyer = User.create!(email: "buyer_unread@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college)
    item = Item.create!(title: "Chair", description: "Office chair", price: 20, user: seller, college: college)
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)

    allow(ChatChannel).to receive(:user_viewing_room?).with(chat_room.id, seller.id).and_return(false)
    expect(chat_room).to receive(:increment_unread_for!).with(seller)

    Message.create!(user: buyer, chat_room: chat_room, content: "Offline message")
  end
end
