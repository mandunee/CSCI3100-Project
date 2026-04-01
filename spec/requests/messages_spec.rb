require 'rails_helper'

RSpec.describe "Messages", type: :request do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller@example.com", password: "password", first_name: "John", last_name: "Doe", college: college) }
  let(:buyer) { User.create!(email: "buyer@example.com", password: "password", first_name: "Jane", last_name: "Smith", college: college) }
  let(:item) { Item.create!(title: "Test Item", description: "Test Description", price: 100, user: seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }

  before do
    sign_in buyer
  end

  describe "POST /chat_rooms/:chat_room_id/messages" do
    it "creates a new message and broadcasts it" do
      expect {
        post chat_room_messages_path(chat_room), params: { message: { content: "Hello there!" } }
      }.to change(Message, :count).by(1)

      expect(response).to redirect_to(chat_room_path(chat_room))
      expect(Message.last.content).to eq("Hello there!")
      expect(Message.last.user).to eq(buyer)
    end

    it "redirects safely and alerts if the room was deleted" do
      chat_room.destroy
      expect {
        post chat_room_messages_path(chat_room), params: { message: { content: "Uh oh..." } }
      }.not_to change(Message, :count)

      expect(response).to redirect_to(chat_rooms_path)
      expect(flash[:alert]).to eq("This chat room no longer exists.")
    end
  end
end
