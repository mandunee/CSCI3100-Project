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
end
