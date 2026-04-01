require 'rails_helper'

RSpec.describe ChatRoom, type: :model do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller@test.com", password: "password", first_name: "John", last_name: "Doe", college: college) }
  let(:buyer) { User.create!(email: "buyer@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college) }
  let(:item) { Item.create!(title: "Mug", description: "Cup", price: 5.0, user: seller, college: college) }

  it "belongs to an item, a buyer, and a seller" do
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)

    expect(chat_room.buyer).to eq(buyer)
    expect(chat_room.seller).to eq(seller)
    expect(chat_room.item).to eq(item)
  end

  it "is invalid when buyer and seller are the same user" do
    chat_room = ChatRoom.new(item: item, buyer: seller, seller: seller)

    expect(chat_room).not_to be_valid
    expect(chat_room.errors[:buyer_id]).to include("must be different from seller")
  end

  it "prevents duplicate chat rooms for the same item, buyer, and seller" do
    ChatRoom.create!(item: item, buyer: buyer, seller: seller)
    duplicate = ChatRoom.new(item: item, buyer: buyer, seller: seller)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:item_id]).to include("chat room already exists for this item and participants")
  end
end
