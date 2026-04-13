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
  let(:buyer) do
    User.create!(
      email: "home_buyer@test.com",
      password: "password",
      first_name: "Home",
      last_name: "Buyer",
      college: college
    )
  end
  let(:chat_room) { ChatRoom.create!(item: Item.first, buyer: buyer, seller: seller) }

  before do
    Item.create!(title: "Laptop", description: "Thin and light", price: 500, state: "Like New", user: seller, college: college)
    Item.create!(title: "Desk Lamp", description: "Warm light", price: 80, state: "Good", user: seller, college: college)
  end

  it "hides sold items from the main marketplace listing" do
    Item.create!(title: "Sold Laptop", description: "Already sold", price: 300, state: "Good", status: "Sold", user: seller, college: college)

    get root_path

    expect(response).to have_http_status(:success)
    expect(response.body).to include("Laptop")
    expect(response.body).not_to include("Sold Laptop")
  end

  it "hides sold items from marketplace search results" do
    Item.create!(title: "Sold Macbook", description: "Already sold", price: 300, state: "Good", status: "Sold", user: seller, college: college)

    get root_path, params: { query: "Macbook" }

    expect(response).to have_http_status(:success)
    expect(response.body).not_to include("Sold Macbook")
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

  it "caps overly long search query before performing search" do
    long_query = "L" * (HomeController::SEARCH_QUERY_MAX_LENGTH + 50)
    capped_query = long_query.first(HomeController::SEARCH_QUERY_MAX_LENGTH)

    expect(Item).to receive(:search_by_keyword).with(capped_query).and_return(Item.none)

    get root_path, params: { query: long_query }

    expect(response).to have_http_status(:success)
  end

  it "renders the search input with a maxlength cap" do
    get root_path

    expect(response).to have_http_status(:success)
    expect(response.body).to include("name=\"query\"")
    expect(response.body).to include("maxlength=\"#{HomeController::SEARCH_QUERY_MAX_LENGTH}\"")
  end

  it "renders home item titles as a single truncated line" do
    get root_path, params: { query: "Laptop" }

    expect(response).to have_http_status(:success)
    expect(response.body).to include('class="block truncate hover:text-primary-700 transition-colors"')
    expect(response.body).not_to include("break-words whitespace-normal")
  end

  it "shows a visible global chat indicator when signed-in user has unread messages" do
    sign_in buyer
    chat_room.update!(unread_count_buyer: 2)

    get root_path

    expect(response).to have_http_status(:success)
    expect(response.body).to include("id=\"user_#{buyer.id}_unread_indicator\"")
    expect(response.body).to include("id=\"user_#{buyer.id}_mobile_unread_indicator\"")
    expect(response.body).to match(/id="user_#{buyer.id}_unread_indicator"[\s\S]*class="[^"]*rounded-full(?![^"]*hidden)[^"]*"/)
    expect(response.body).to match(/id="user_#{buyer.id}_mobile_unread_indicator"[\s\S]*class="[^"]*rounded-full(?![^"]*hidden)[^"]*"/)
  end

  it "keeps global chat indicator hidden when signed-in user has zero unread messages" do
    sign_in buyer

    get root_path

    expect(response).to have_http_status(:success)
    expect(response.body).to match(/id="user_#{buyer.id}_unread_indicator"[\s\S]*class="[^"]*hidden[^"]*"/)
    expect(response.body).to match(/id="user_#{buyer.id}_mobile_unread_indicator"[\s\S]*class="[^"]*hidden[^"]*"/)
  end
end

