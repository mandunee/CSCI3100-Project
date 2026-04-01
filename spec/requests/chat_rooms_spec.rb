require 'rails_helper'

RSpec.describe "ChatRooms", type: :request do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller@example.com", password: "password", first_name: "John", last_name: "Doe", college: college) }
  let(:buyer) { User.create!(email: "buyer@example.com", password: "password", first_name: "Jane", last_name: "Smith", college: college) }
  let(:item) { Item.create!(title: "Test Item", description: "Test Description", price: 100, user: seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }

  before do
    sign_in buyer
  end

  describe "GET /chat_rooms/:id" do
    it "returns http success for authorized users" do
      get chat_room_path(chat_room)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /chat_rooms" do
    it "returns http success" do
      get chat_rooms_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /chat_rooms" do
    it "creates a new chat room and redirects to it" do
      expect {
        post chat_rooms_path, params: { item_id: item.id }
      }.to change(ChatRoom, :count).by(1)

      expect(response).to redirect_to(chat_room_path(ChatRoom.last))
    end

    it "redirects to existing chat room if one exists" do
      existing_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)

      expect {
        post chat_rooms_path, params: { item_id: item.id }
      }.not_to change(ChatRoom, :count)

      expect(response).to redirect_to(chat_room_path(existing_room))
    end
  end
end
