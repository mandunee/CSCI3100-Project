require 'rails_helper'

RSpec.describe "Messages", type: :request do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller@example.com", password: "password", first_name: "John", last_name: "Doe", college: college) }
  let(:buyer) { User.create!(email: "buyer@example.com", password: "password", first_name: "Jane", last_name: "Smith", college: college) }
  let(:item) { Item.create!(title: "Test Item", description: "Test Description", price: 100, state: "Good", user: seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }

  before do
    sign_in buyer
  end

  describe "POST /chat_rooms/:chat_room_id/messages" do
    it "returns ok for turbo stream requests without redirecting" do
      allow(ActionCable.server).to receive(:broadcast)

      post chat_room_messages_path(chat_room),
           params: { message: { content: "Turbo send" } },
           headers: { "ACCEPT" => "text/vnd.turbo-stream.html" }

      expect(response).to have_http_status(:ok)
      expect(response).not_to be_redirect
      expect(ActionCable.server).to have_received(:broadcast).with(
        "chat_room_#{chat_room.id}",
        hash_including(:message, user_id: buyer.id)
      )
    end

    it "creates a new message and broadcasts it" do
      allow(ActionCable.server).to receive(:broadcast)

      expect {
        post chat_room_messages_path(chat_room), params: { message: { content: "Hello there!" } }
      }.to change(Message, :count).by(1)

      expect(ActionCable.server).to have_received(:broadcast).with(
        "chat_room_#{chat_room.id}",
        hash_including(:message, user_id: buyer.id)
      )

      expect(response).to redirect_to(chat_room_path(chat_room))
      expect(Message.last.content).to eq("Hello there!")
      expect(Message.last.user).to eq(buyer)
    end

    it "broadcast payload includes sender metadata for live alignment" do
      allow(ActionCable.server).to receive(:broadcast)

      post chat_room_messages_path(chat_room), params: { message: { content: "Who sent this?" } }

      expect(ActionCable.server).to have_received(:broadcast).with(
        "chat_room_#{chat_room.id}",
        hash_including(
          user_id: buyer.id,
          message: include("data-sender-id=\"#{buyer.id}\"")
        )
      )
    end

    it "redirects safely and alerts if the room was deleted" do
      chat_room.destroy
      expect {
        post chat_room_messages_path(chat_room), params: { message: { content: "Uh oh..." } }
      }.not_to change(Message, :count)

      expect(response).to redirect_to(chat_rooms_path)
      expect(flash[:alert]).to eq("This chat room no longer exists.")
    end

    it "increments seller unread count when buyer sends a message" do
      allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)

      expect {
        post chat_room_messages_path(chat_room), params: { message: { content: "Buyer message" } }
      }.to change(Message, :count).by(1)

      expect(chat_room.reload.unread_count_seller).to eq(1)
      expect(chat_room.unread_count_buyer).to eq(0)
      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "user_#{seller.id}_inbox_counts",
        hash_including(target: "user_#{seller.id}_unread_total", partial: "chat_rooms/unread_total")
      )
    end

    it "increments buyer unread count when seller sends a message" do
      sign_out buyer
      sign_in seller

      expect {
        post chat_room_messages_path(chat_room), params: { message: { content: "Seller message" } }
      }.to change(Message, :count).by(1)

      expect(chat_room.reload.unread_count_buyer).to eq(1)
      expect(chat_room.unread_count_seller).to eq(0)
    end

    it "allows the seller to create a new message and broadcasts it" do
      sign_out buyer
      sign_in seller

      allow(ActionCable.server).to receive(:broadcast)

      expect {
        post chat_room_messages_path(chat_room), params: { message: { content: "Yes, still available." } }
      }.to change(Message, :count).by(1)

      expect(ActionCable.server).to have_received(:broadcast).with(
        "chat_room_#{chat_room.id}",
        hash_including(:message, user_id: seller.id)
      )

      expect(response).to redirect_to(chat_room_path(chat_room))
      expect(Message.last.content).to eq("Yes, still available.")
      expect(Message.last.user).to eq(seller)
    end

    context "security and edge cases" do
      let(:hacker) { User.create!(email: "hacker@example.com", password: "password", first_name: "Evil", last_name: "Hacker", college: college) }

      it "prevents unauthorized users from posting to the chat room" do
        sign_out buyer
        sign_in hacker

        expect {
          post chat_room_messages_path(chat_room), params: { message: { content: "I am spoofing!" } }
        }.not_to change(Message, :count)

        expect(response).to redirect_to(chat_rooms_path)
        expect(flash[:alert]).to eq("You are not authorized to view this chat room.")
      end

      it "does not create empty messages" do
        expect {
          post chat_room_messages_path(chat_room), params: { message: { content: "" } }
        }.not_to change(Message, :count)

        expect(response).to have_http_status(:unprocessable_content)
      end

        it "does not create messages longer than the maximum length" do
          too_long_content = "M" * (Message::CONTENT_MAX_LENGTH + 1)

          expect {
            post chat_room_messages_path(chat_room), params: { message: { content: too_long_content } }
          }.not_to change(Message, :count)

          expect(response).to have_http_status(:unprocessable_content)
        end
    end
  end
end