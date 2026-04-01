require 'rails_helper'

RSpec.describe "Items", type: :request do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller@example.com", password: "password", first_name: "John", last_name: "Doe", college: college) }
  let(:other_user) { User.create!(email: "other@example.com", password: "password", first_name: "Bob", last_name: "Builder", college: college) }
  let!(:item) { Item.create!(title: "Test Item", description: "Test Description", price: 100, user: seller, college: college) }

  describe "Authenticated Item Management" do
    before do
      sign_in seller
    end

    it "GET /items returns my items" do
      get items_path
      expect(response).to have_http_status(:success)
    end

    it "POST /items creates an item and redirects" do
      expect {
        post items_path, params: { item: { title: "New Book", price: 20, description: "Math math" } }
      }.to change(Item, :count).by(1)

      expect(response).to be_redirect
      expect(Item.last.user).to eq(seller)
      expect(Item.last.college).to eq(college)
    end

    it "DELETE /items/:id destroys the item" do
      expect {
        delete item_path(item)
      }.to change(Item, :count).by(-1)
      
      expect(response).to redirect_to(items_path)
    end
  end

  describe "Security" do
    before do
      sign_in other_user
    end

    it "cannot delete someone elses item" do
      delete item_path(item)
      expect(response).to redirect_to(items_path)
      expect(flash[:alert]).to eq("Item not found or you are not authorized to view it.")
    end
  end
end
