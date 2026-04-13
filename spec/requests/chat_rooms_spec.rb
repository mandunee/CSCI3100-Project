require 'rails_helper'

RSpec.describe "ChatRooms", type: :request do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller@example.com", password: "password", first_name: "John", last_name: "Doe", college: college) }
  let(:buyer) { User.create!(email: "buyer@example.com", password: "password", first_name: "Jane", last_name: "Smith", college: college) }
  let(:item) { Item.create!(title: "Test Item", description: "Test Description", price: 100, state: "Good", user: seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }

  before do
    sign_in buyer
  end

  describe "GET /chat_rooms/:id" do
    it "returns http success for authorized users" do
      get chat_room_path(chat_room)
      expect(response).to have_http_status(:success)
    end

    it "does not render the floating sell button on the chat room page" do
      get chat_room_path(chat_room)

      expect(response.body).not_to include("fixed bottom-8 right-8")
      expect(response.body).to include("id=\"new_message\"")
    end

    it "redirects unauthorized users away from the chat room" do
      outsider = User.create!(email: "outsider@example.com", password: "password", first_name: "Out", last_name: "Sider", college: college)
      sign_out buyer
      sign_in outsider

      get chat_room_path(chat_room)

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("You are not authorized to view this chat.")
    end

    it "redirects safely if the chat room has been deleted" do
      chat_room.destroy
      get chat_room_path(chat_room)
      expect(response).to redirect_to(chat_rooms_path)
      expect(flash[:alert]).to eq("This chat room no longer exists.")
    end

    it "marks the current user's unread count as read" do
      chat_room.update!(unread_count_buyer: 2, unread_count_seller: 4)
      allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)

      get chat_room_path(chat_room)

      expect(chat_room.reload.unread_count_buyer).to eq(0)
      expect(chat_room.unread_count_seller).to eq(4)
      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "user_#{buyer.id}_inbox_counts",
        hash_including(target: "chat_room_#{chat_room.id}_unread_for_#{buyer.id}", partial: "chat_rooms/unread_badge")
      )
    end

    it "does not mark unread as read on prefetch requests" do
      chat_room.update!(unread_count_buyer: 2, unread_count_seller: 4)

      get chat_room_path(chat_room), headers: { "Purpose" => "prefetch" }

      expect(chat_room.reload.unread_count_buyer).to eq(2)
      expect(chat_room.unread_count_seller).to eq(4)
    end

    it "renders inbox sidebar shortcuts on the chat page" do
      seller_two = User.create!(email: "seller_two@example.com", password: "password", first_name: "Alex", last_name: "Two", college: college)
      item_two = Item.create!(title: "Keyboard", description: "Mechanical", price: 240, state: "Like New", user: seller_two, college: college)
      other_room = ChatRoom.create!(item: item_two, buyer: buyer, seller: seller_two)

      get chat_room_path(chat_room)

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Inbox")
      expect(response.body).to include("id=\"user_#{buyer.id}_inbox_panel\"")
      expect(response.body).to include(chat_room_path(other_room))
      expect(response.body).to include("Keyboard")
    end
  end

  describe "GET /chat_rooms" do
    it "returns http success" do
      get chat_rooms_path
      expect(response).to have_http_status(:success)
    end

    it "redirects unauthenticated users to sign in" do
      sign_out buyer

      get chat_rooms_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "shows per-chat unread count and aggregate unread total" do
      chat_room.update!(unread_count_buyer: 2, unread_count_seller: 0)

      get chat_rooms_path

      expect(response.body).to include("Inbox")
      expect(response.body).to include("Unread")
      expect(response.body).to include("2 unread")
    end

    it "disables turbo prefetch for chat room links" do
      chat_room
      get chat_rooms_path

      expect(response.body).to include('data-turbo-prefetch="false"')
    end
  end

  describe "GET /chat_rooms/unread_snapshot" do
    it "returns unread counts for the current user" do
      other_buyer = User.create!(email: "buyer2@example.com", password: "password", first_name: "Amy", last_name: "Lee", college: college)
      other_room = ChatRoom.create!(item: item, buyer: other_buyer, seller: seller)

      chat_room.update!(unread_count_buyer: 2, unread_count_seller: 5)
      other_room.update!(unread_count_buyer: 7, unread_count_seller: 0)

      get unread_snapshot_chat_rooms_path, as: :json

      expect(response).to have_http_status(:ok)
      payload = JSON.parse(response.body)

      expect(payload["user_id"]).to eq(buyer.id)
      expect(payload["unread_total"]).to eq(2)
      expect(payload["inbox_room_ids"]).to eq(chat_room.id.to_s)
      expect(payload["inbox_panel_html"]).to include("Inbox")
      expect(payload.dig("chat_rooms", chat_room.id.to_s)).to eq(2)
      expect(payload.dig("chat_rooms", other_room.id.to_s)).to be_nil
    end

    it "requires authentication" do
      sign_out buyer

      get unread_snapshot_chat_rooms_path, as: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /chat_rooms" do
    it "creates a new chat room and redirects to it" do
      allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)

      expect {
        post chat_rooms_path, params: { item_id: item.id }
      }.to change(ChatRoom, :count).by(1)

      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "user_#{buyer.id}_inbox_counts",
        hash_including(target: "user_#{buyer.id}_inbox_panel", partial: "chat_rooms/inbox_panel")
      )
      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "user_#{seller.id}_inbox_counts",
        hash_including(target: "user_#{seller.id}_inbox_panel", partial: "chat_rooms/inbox_panel")
      )

      expect(response).to redirect_to(chat_room_path(ChatRoom.last))
    end

    it "redirects to existing chat room if one exists" do
      existing_room = ChatRoom.create!(item: item, buyer: buyer, seller: seller)

      expect {
        post chat_rooms_path, params: { item_id: item.id }
      }.not_to change(ChatRoom, :count)

      expect(response).to redirect_to(chat_room_path(existing_room))
    end

    it "prevents users from messaging themselves" do
      sign_out buyer
      sign_in seller

      expect {
        post chat_rooms_path, params: { item_id: item.id }
      }.not_to change(ChatRoom, :count)

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("You cannot message yourself.")
    end

    it "redirects unauthenticated users to sign in" do
      sign_out buyer

      post chat_rooms_path, params: { item_id: item.id }

      expect(response).to redirect_to(new_user_session_path)
    end

    it "redirects with alert when chat room creation fails validation" do
      allow(ChatRoom).to receive(:find_by).and_return(nil)
      invalid_chat_room = ChatRoom.new
      allow(ChatRoom).to receive(:create).and_return(invalid_chat_room)

      post chat_rooms_path, params: { item_id: item.id }

      expect(response).to redirect_to(chat_rooms_path)
      expect(flash[:alert]).to eq("Unable to create chat room.")
    end
  end

  describe "DELETE /chat_rooms/:id" do
    it "deletes the chat room and redirects to index if user is a participant" do
      room_to_delete = ChatRoom.create!(item: item, buyer: buyer, seller: seller)
      allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
      
      expect {
        delete chat_room_path(room_to_delete)
      }.to change(ChatRoom, :count).by(-1)

      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "user_#{buyer.id}_inbox_counts",
        hash_including(target: "user_#{buyer.id}_inbox_panel", partial: "chat_rooms/inbox_panel")
      )
      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "user_#{seller.id}_inbox_counts",
        hash_including(target: "user_#{seller.id}_inbox_panel", partial: "chat_rooms/inbox_panel")
      )

      expect(response).to redirect_to(chat_rooms_path)
      expect(flash[:notice]).to eq("Chat room got successfully deleted.")
    end

    it "does not delete and redirects if user is not a participant" do
      other_user = User.create!(email: "other@example.com", password: "password", first_name: "Bob", last_name: "Builder", college: college)
      room_to_delete = ChatRoom.create!(item: item, buyer: seller, seller: other_user) # buyer is not part of this chat
      
      expect {
        delete chat_room_path(room_to_delete)
      }.not_to change(ChatRoom, :count)

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("You are not authorized to delete this chat.")
    end
  end

  describe "PATCH /chat_rooms/:id/mark_read" do
    it "marks unread count as read for participant" do
      chat_room.update!(unread_count_buyer: 3, unread_count_seller: 1)

      patch mark_read_chat_room_path(chat_room)

      expect(response).to have_http_status(:ok)
      expect(chat_room.reload.unread_count_buyer).to eq(0)
    end

    it "returns forbidden for non-participants" do
      outsider = User.create!(email: "outsider_mark_read@example.com", password: "password", first_name: "Out", last_name: "Sider", college: college)
      sign_out buyer
      sign_in outsider

      patch mark_read_chat_room_path(chat_room)

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "PATCH /chat_rooms/:id item status transitions" do
    it "allows seller to reserve an available item from the chat room" do
      sign_out buyer
      sign_in seller

      patch reserve_item_chat_room_path(chat_room)

      expect(response).to redirect_to(chat_room_path(chat_room))
      expect(flash[:notice]).to eq("Item reserved for this buyer.")
      expect(item.reload.status).to eq("Reserved")
      expect(item.reserved_at).to be_present
    end

    it "blocks buyer from changing item status" do
      patch reserve_item_chat_room_path(chat_room)

      expect(response).to redirect_to(chat_room_path(chat_room))
      expect(flash[:alert]).to eq("Only the seller can update item status.")
      expect(item.reload.status).to eq("Available")
    end

    it "allows seller to release a reserved item" do
      item.update!(status: "Reserved", reserved_at: 1.hour.ago)
      sign_out buyer
      sign_in seller

      patch release_item_chat_room_path(chat_room)

      expect(response).to redirect_to(chat_room_path(chat_room))
      expect(flash[:notice]).to eq("Reservation released. Item is available again.")
      expect(item.reload.status).to eq("Available")
      expect(item.reserved_at).to be_nil
    end

    it "allows seller to mark a reserved item as sold" do
      item.update!(status: "Reserved", reserved_at: 30.minutes.ago)
      sign_out buyer
      sign_in seller

      patch mark_sold_chat_room_path(chat_room)

      expect(response).to redirect_to(chat_room_path(chat_room))
      expect(flash[:notice]).to eq("Item marked as sold. This cannot be undone.")
      expect(item.reload.status).to eq("Sold")
      expect(item.reserved_at).to be_nil
    end

    it "does not allow marking sold directly from available" do
      sign_out buyer
      sign_in seller

      patch mark_sold_chat_room_path(chat_room)

      expect(response).to redirect_to(chat_room_path(chat_room))
      expect(flash[:alert]).to eq("Only reserved items can be marked sold.")
      expect(item.reload.status).to eq("Available")
    end
  end
end
