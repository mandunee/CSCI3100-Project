require 'rails_helper'

RSpec.describe "Items", type: :request do
  let!(:college) { College.create!(name: "Shaw College") }
  let!(:user) { User.create!(email: "test@link.cuhk.edu.hk", password: "password", first_name: "test", last_name: "user", college: college) }
  let!(:item) { Item.create!(title: "test", price: 100, description: "Good", college: college, user: user) }

  describe "GET /items" do
    it "returns http success" do
      sign_in user
      get items_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /items/:id" do
    it "returns http success" do
      get item_path(item)
      expect(response).to have_http_status(:success)
    end
  end
end