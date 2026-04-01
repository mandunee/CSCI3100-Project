require 'rails_helper'

RSpec.describe ChatRoom, type: :model do
  it "belongs to an item, a buyer, and a seller" do
    college = College.create!(name: "Test College")
    seller = User.create!(email: "seller@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    buyer = User.create!(email: "buyer@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college)
    item = Item.create!(title: "Mug", description: "Cup", price: 5.0, user: seller, college: college)
    
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)

    expect(chat_room.buyer).to eq(buyer)
    expect(chat_room.seller).to eq(seller)
    expect(chat_room.item).to eq(item)
  end
end
