require 'rails_helper'

RSpec.describe ChatRoom, type: :model do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller@test.com", password: "password", first_name: "John", last_name: "Doe", college: college) }
  let(:buyer) { User.create!(email: "buyer@test.com", password: "password", first_name: "Jane", last_name: "Doe", college: college) }
  let(:item) { Item.create!(title: "Mug", description: "Cup", price: 5.0, state: "Good", user: seller, college: college) }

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

  it "returns per-user unread count" do
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller, unread_count_buyer: 2, unread_count_seller: 1)

    expect(chat_room.unread_count_for(buyer)).to eq(2)
    expect(chat_room.unread_count_for(seller)).to eq(1)
  end

  it "increments unread count for the requested participant" do
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)
    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)

    chat_room.increment_unread_for!(buyer)
    chat_room.increment_unread_for!(seller)

    expect(chat_room.reload.unread_count_buyer).to eq(1)
    expect(chat_room.unread_count_seller).to eq(1)
    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
      "user_#{buyer.id}_inbox_counts",
      hash_including(target: "user_#{buyer.id}_unread_total", partial: "chat_rooms/unread_total")
    )
    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
      "user_#{seller.id}_inbox_counts",
      hash_including(target: "chat_room_#{chat_room.id}_unread_for_#{seller.id}", partial: "chat_rooms/unread_badge")
    )
  end

  it "marks unread count as read for a participant" do
    chat_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller, unread_count_buyer: 3, unread_count_seller: 4)
    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
    original_updated_at = chat_room.updated_at

    chat_room.mark_read_for!(buyer)

    expect(chat_room.reload.unread_count_buyer).to eq(0)
    expect(chat_room.unread_count_seller).to eq(4)
    expect(chat_room.updated_at).to eq(original_updated_at)
    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
      "user_#{buyer.id}_inbox_counts",
      hash_including(target: "user_#{buyer.id}_unread_total", partial: "chat_rooms/unread_total")
    )
  end
end
