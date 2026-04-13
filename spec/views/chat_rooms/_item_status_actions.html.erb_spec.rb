require 'rails_helper'

RSpec.describe "chat_rooms/_item_status_actions.html.erb", type: :view do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller-actions@test.com", password: "password", first_name: "Sam", last_name: "Seller", college: college) }
  let(:buyer) { User.create!(email: "buyer-actions@test.com", password: "password", first_name: "Bob", last_name: "Buyer", college: college) }
  let(:item) { Item.create!(title: "Desk Lamp", description: "Bright lamp", price: 120, state: "Good", status: item_status, user: seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }

  context "when current user is seller" do
    context "and item is available" do
      let(:item_status) { "Available" }

      it "shows dropdown with reserve action" do
        render partial: "chat_rooms/item_status_actions", locals: { chat_room: chat_room, current_user: seller }

        expect(rendered).to include("data-status-menu-trigger=\"true\"")
        expect(rendered).to include("Available")
        expect(rendered).to include("Reserve for this buyer")
        expect(rendered).not_to include("Release reservation")
        expect(rendered).not_to include("Mark as sold")
      end
    end

    context "and item is reserved" do
      let(:item_status) { "Reserved" }

      it "shows dropdown with release and sold actions" do
        render partial: "chat_rooms/item_status_actions", locals: { chat_room: chat_room, current_user: seller }

        expect(rendered).to include("data-status-menu-trigger=\"true\"")
        expect(rendered).to include("Reserved")
        expect(rendered).to include("Release reservation")
        expect(rendered).to include("Mark as sold")
        expect(rendered).to include("This cannot be undone.")
      end
    end

    context "and item is sold" do
      let(:item_status) { "Sold" }

      it "renders sold badge but no dropdown trigger" do
        render partial: "chat_rooms/item_status_actions", locals: { chat_room: chat_room, current_user: seller }

        expect(rendered).to include("Sold")
        expect(rendered).not_to include("data-status-menu-trigger=\"true\"")
      end
    end
  end

  context "when current user is buyer" do
    let(:item_status) { "Reserved" }

    it "renders status badge without seller controls" do
      render partial: "chat_rooms/item_status_actions", locals: { chat_room: chat_room, current_user: buyer }

      expect(rendered).to include("Reserved")
      expect(rendered).not_to include("data-status-menu-trigger=\"true\"")
      expect(rendered).not_to include("Reserve for this buyer")
    end
  end
end
