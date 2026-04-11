require 'rails_helper'

RSpec.describe Message, type: :model do
  it "belongs to a user and chat_room and requires content" do
    college = College.create!(name: "Test College")
    seller = User.create!(email: "seller@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    buyer = User.create!(email: "buyer@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college)
    item = Item.create!(title: "Mug", description: "Cup", price: 5.0, state: "Good", user: seller, college: college)
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)
    
    empty_message = Message.new(user: buyer, chat_room: chat_room, content: nil)
    expect(empty_message).not_to be_valid

    valid_message = Message.new(user: buyer, chat_room: chat_room, content: "Hello!")
    expect(valid_message).to be_valid
  end

  it "increments unread count for recipient on create" do
    college = College.create!(name: "Unread College")
    seller = User.create!(email: "seller_unread@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    buyer = User.create!(email: "buyer_unread@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college)
    item = Item.create!(title: "Chair", description: "Office chair", price: 20, state: "Good", user: seller, college: college)
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)

    expect(chat_room).to receive(:increment_unread_for!).with(seller)

    Message.create!(user: buyer, chat_room: chat_room, content: "New message")
  end

  it "is invalid when content exceeds the maximum length" do
    college = College.create!(name: "Long Message College")
    seller = User.create!(email: "seller_long_msg@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    buyer = User.create!(email: "buyer_long_msg@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college)
    item = Item.create!(title: "Desk", description: "Office desk", price: 50, state: "Good", user: seller, college: college)
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)
    too_long_content = "M" * (Message::CONTENT_MAX_LENGTH + 1)

    message = Message.new(user: buyer, chat_room: chat_room, content: too_long_content)

    expect(message).not_to be_valid
    expect(message.errors[:content]).to include("is too long (maximum is #{Message::CONTENT_MAX_LENGTH} characters)")
  end
end
