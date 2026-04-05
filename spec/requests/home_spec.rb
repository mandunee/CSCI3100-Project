require "rails_helper"

RSpec.describe "Home", type: :request do
  let(:college) { College.create!(name: "Home Test College") }
  let(:seller) do
    User.create!(
      email: "home_seller@test.com",
      password: "password",
      first_name: "Home",
      last_name: "Seller",
      college: college
    )
  end

  before do
    Item.create!(title: "Laptop", description: "Thin and light", price: 500, user: seller, college: college)
    Item.create!(title: "Desk Lamp", description: "Warm light", price: 80, user: seller, college: college)
  end

  it "shows search results for matching query" do
    get root_path, params: { query: "Laptop" }

    expect(response).to have_http_status(:success)
    expect(response.body).to include("Laptop")
    expect(response.body).not_to include("Desk Lamp")
  end

  it "shows suggestion for close typo query" do
    get root_path, params: { query: "latop" }

    expect(response).to have_http_status(:success)
    expect(response.body).to include("Showing results for:")
    expect(response.body).to include("laptop")
  end
end

