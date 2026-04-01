require 'rails_helper'

RSpec.describe "Items", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/items"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      college = College.create!(name: "Shaw College")
      
      user = User.create!(
        email: "test@link.cuhk.edu.hk",
        password: "password123",
        first_name: "Test",
        last_name: "User",
        college: college
      )
      
      item = Item.create!(
        title: "test item",
        description: "test item",
        price: 100,
        state: "available",
        user: user,
        college: college
      )

      get item_path(item)

      expect(response).to have_http_status(:success)
    end
  end
end