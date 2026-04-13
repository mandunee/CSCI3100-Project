require 'rails_helper'

RSpec.describe "chat_rooms/show.html.erb", type: :view do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller-view@test.com", password: "password", first_name: "Sam", last_name: "Seller", college: college) }
  let(:buyer) { User.create!(email: "buyer-view@test.com", password: "password", first_name: "Bob", last_name: "Buyer", college: college) }
  let(:other_seller) { User.create!(email: "seller-two@test.com", password: "password", first_name: "Alex", last_name: "Seller", college: college) }
  let(:item) { Item.create!(title: "Desk Lamp", description: "Bright lamp", price: 120, state: "Good", user: seller, college: college) }
  let(:other_item) { Item.create!(title: "Monitor", description: "24-inch", price: 300, state: "Like New", user: other_seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }
  let(:other_chat_room) { ChatRoom.create!(item: other_item, buyer: buyer, seller: other_seller) }

  before do
    Message.create!(chat_room: chat_room, user: buyer, content: "Hi, is this available?")
    assign(:chat_room, chat_room)
    assign(:chat_rooms, [chat_room, other_chat_room])
    assign(:message, Message.new)
    allow(view).to receive(:current_user).and_return(buyer)
  end

  it "renders chat room details, existing messages, and message form" do
    render

    expect(rendered).to include("Chat for Desk Lamp")
    expect(rendered).to include("Hi, is this available?")
    expect(rendered).to include("id=\"new_message\"")
    expect(rendered).to include("id=\"message_content\"")
    expect(rendered).to include("Send message")
    expect(rendered).to include("Inbox")
    expect(rendered).to include("Desk Lamp")
    expect(rendered).to include("Monitor")
    expect(rendered).to include("id=\"user_#{buyer.id}_inbox_panel\"")
    expect(rendered).to include("data-chat-room-id=\"#{chat_room.id}\"")
    expect(rendered).to include("data-current-user-id=\"#{buyer.id}\"")
    expect(rendered).to include(chat_room_path(other_chat_room))
    expect(rendered).to include("id=\"chat-item-title\"")
    expect(rendered).to include("Available")
  end
end
