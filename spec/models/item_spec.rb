require 'rails_helper'

RSpec.describe Item, type: :model do
  it "belongs to a user and requires title and price" do
    college = College.create!(name: "Test College")
    seller = User.create!(email: "seller@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    
    empty_item = Item.new(user: seller, college: college)
    expect(empty_item).not_to be_valid

    invalid_price = Item.new(title: "Pen", price: -5, user: seller, college: college)
    expect(invalid_price).not_to be_valid

    valid_item = Item.new(title: "Pen", price: 2, state: "Good", user: seller, college: college)
    expect(valid_item).to be_valid
  end

  it "enforces maximum lengths for title and description" do
    college = College.create!(name: "Validation College")
    seller = User.create!(email: "validator@test.com", password: "password", first_name: "Valid", last_name: "User", college: college)

    too_long_title = "T" * (Item::TITLE_MAX_LENGTH + 1)
    too_long_description = "D" * (Item::DESCRIPTION_MAX_LENGTH + 1)

    item_with_long_title = Item.new(title: too_long_title, description: "ok", price: 10, user: seller, college: college)
    item_with_long_description = Item.new(title: "Valid title", description: too_long_description, price: 10, user: seller, college: college)

    expect(item_with_long_title).not_to be_valid
    expect(item_with_long_title.errors[:title]).to include("is too long (maximum is #{Item::TITLE_MAX_LENGTH} characters)")

    expect(item_with_long_description).not_to be_valid
    expect(item_with_long_description.errors[:description]).to include("is too long (maximum is #{Item::DESCRIPTION_MAX_LENGTH} characters)")
  end

  it "requires state to be present and one of the allowed conditions" do
    college = College.create!(name: "State Validation College")
    seller = User.create!(email: "state-validator@test.com", password: "password", first_name: "State", last_name: "User", college: college)

    missing_state_item = Item.new(title: "Desk", description: "wooden desk", price: 100, state: nil, user: seller, college: college)
    invalid_state_item = Item.new(title: "Chair", description: "office chair", price: 80, state: "Excellent", user: seller, college: college)
    valid_state_item = Item.new(title: "Lamp", description: "LED", price: 20, state: "Good", user: seller, college: college)

    expect(missing_state_item).not_to be_valid
    expect(missing_state_item.errors[:state]).to include("can't be blank")

    expect(invalid_state_item).not_to be_valid
    expect(invalid_state_item.errors[:state]).to include("is not included in the list")

    expect(valid_state_item).to be_valid
  end

  it "enforces a maximum price" do
    college = College.create!(name: "Price Validation College")
    seller = User.create!(email: "price-validator@test.com", password: "password", first_name: "Price", last_name: "User", college: college)

    too_high_price_item = Item.new(title: "Desk", description: "wooden desk", price: Item::PRICE_MAX + 1, state: "Good", user: seller, college: college)
    valid_price_item = Item.new(title: "Chair", description: "office chair", price: Item::PRICE_MAX, state: "Good", user: seller, college: college)

    expect(too_high_price_item).not_to be_valid
    expect(too_high_price_item.errors[:price]).to include("must be less than or equal to #{Item::PRICE_MAX}")

    expect(valid_price_item).to be_valid
  end

  it "allows only known item statuses when provided" do
    college = College.create!(name: "Status Validation College")
    seller = User.create!(email: "status-validator@test.com", password: "password", first_name: "Status", last_name: "User", college: college)

    invalid_status_item = Item.new(title: "Desk", description: "wooden desk", price: 100, state: "Good", status: "Pending", user: seller, college: college)
    available_status_item = Item.new(title: "Chair", description: "office chair", price: 80, state: "Good", status: "Available", user: seller, college: college)
    nil_status_item = Item.new(title: "Lamp", description: "LED", price: 20, state: "Good", status: nil, user: seller, college: college)

    expect(invalid_status_item).not_to be_valid
    expect(invalid_status_item.errors[:status]).to include("is not included in the list")

    expect(available_status_item).to be_valid
    expect(nil_status_item).to be_valid
  end

  it "filters items with public locations" do
    college = College.create!(name: "Location Scope College")
    seller = User.create!(email: "location@test.com", password: "password", first_name: "Location", last_name: "User", college: college)

    public_item = Item.create!(title: "Public Desk", description: "Visible on map", price: 50, state: "Good", location_is_public: true, user: seller, college: college)
    private_item = Item.create!(title: "Private Chair", description: "Hidden from map", price: 30, state: "Good", location_is_public: false, user: seller, college: college)

    expect(Item.with_public_location).to include(public_item)
    expect(Item.with_public_location).not_to include(private_item)
  end

  it "excludes sold items from the not_sold scope" do
    college = College.create!(name: "Not Sold Scope College")
    seller = User.create!(email: "notsold@test.com", password: "password", first_name: "Scope", last_name: "User", college: college)

    available_item = Item.create!(title: "Available Desk", description: "Good", price: 100, state: "Good", status: "Available", user: seller, college: college)
    sold_item = Item.create!(title: "Sold Desk", description: "Sold", price: 100, state: "Good", status: "Sold", user: seller, college: college)

    expect(Item.not_sold).to include(available_item)
    expect(Item.not_sold).not_to include(sold_item)
  end

  describe '.search_by_keyword' do
    let!(:college) { College.create!(name: "Search Test College") }
    let!(:user) { User.create!(email: "searcher@test.com", password: "password", first_name: "Test", last_name: "User", college: college) }
    
    let!(:item1) { Item.create!(title: "Apple Macbook Pro", description: "M1 chip 2020", price: 1000, state: "Like New", user: user, college: college) }
    let!(:item2) { Item.create!(title: "Apple iPad Air", description: "Blue 64GB", price: 500, state: "Good", user: user, college: college) }
    let!(:item3) { Item.create!(title: "Samsung Galaxy S21", description: "Android phone", price: 600, state: "Fair", user: user, college: college) }

    it "returns items matching the title prefix" do
      results = Item.search_by_keyword("App")
      expect(results).to include(item1, item2)
      expect(results).not_to include(item3)
    end

    it "returns items matching words in the description" do
      results = Item.search_by_keyword("M1")
      expect(results).to include(item1)
      expect(results).not_to include(item2, item3)
    end

    it "returns items using trigram similarity for typos" do
      results = Item.search_by_keyword("Samusng")
      expect(results).to include(item3)
    end

    it "returns empty array if no matches found" do
      results = Item.search_by_keyword("Nonexistent")
      expect(results).to be_empty
    end
  end

  describe '.suggest_keyword' do
    let!(:college) { College.create!(name: "Suggest Test College") }
    let!(:user) { User.create!(email: "suggest@test.com", password: "password", first_name: "Suggest", last_name: "User", college: college) }

    before do
      Item.create!(title: "Laptop Stand", description: "Useful", price: 120, state: "Good", user: user, college: college)
    end

    it "returns a correction for a close typo" do
      expect(Item.suggest_keyword("latop")).to eq("laptop")
    end

    it "returns nil for exact matches" do
      expect(Item.suggest_keyword("laptop")).to be_nil
    end
  end

  describe 'Active Storage image attachments' do
    let!(:college) { College.create(name: "Image Test College") }
    let!(:user) { User.create!(email: "imager@test.com", password: "password", first_name: "Image", last_name: "User", college: college) }

    let(:item) { Item.new(title: "Used MacBook Pro", description: "Good condition", price: 8000, state: "Like New", user: user, college: college) }

    it "can have multiple images attached" do
      file_path = Rails.root.join('spec', 'fixtures', 'files', 'macbook.jpg')
      item.images.attach(io: File.open(file_path), filename: 'macbook.jpg', content_type: 'image/jpeg')

      expect(item.images).to be_attached
      expect(item.images.count).to eq(1)
    end

    it "is valid without an image (images are optional)" do
      item.save!
      expect(item).to be_valid
      expect(item.images).not_to be_attached
    end

    it "rejects unsupported image content types" do
      file_path = Rails.root.join('spec', 'fixtures', 'files', 'document.pdf')
      item.images.attach(io: File.open(file_path), filename: 'document.pdf', content_type: 'application/pdf')

      expect(item).not_to be_valid
      expect(item.errors[:images]).to include("must be a JPEG, PNG, WEBP, or GIF")
    end

    it "rejects images larger than 5MB" do
      file_path = Rails.root.join('spec', 'fixtures', 'files', 'too_large_image.jpg')
      item.images.attach(io: File.open(file_path), filename: 'too_large_image.jpg', content_type: 'image/jpeg')

      expect(item).not_to be_valid
      expect(item.errors[:images].any? { |msg| msg.include?("too large") }).to be(true)
    end
  end
end

RSpec.describe "Items Search Request", type: :request do
  let!(:college) { College.create!(name: "Request Test College") }
  let!(:user) { User.create!(email: "request@example.com", password: "password", first_name: "Test", last_name: "User", college: college) }
  
  let!(:item1) { Item.create!(title: "Apple MacBook Pro", price: 1000, state: "Like New", description: "Laptop", user: user, college: college) }
  let!(:item2) { Item.create!(title: "Apple iPad Air", price: 500, state: "Good", description: "Tablet", user: user, college: college) }
  let!(:item3) { Item.create!(title: "Samsung Galaxy", price: 300, state: "Fair", description: "Phone", user: user, college: college) }
  let!(:sold_item) { Item.create!(title: "Apple Sold Device", price: 450, state: "Good", status: "Sold", description: "Sold already", user: user, college: college) }

  before do
    sign_in user
  end

  describe "GET /items" do
    it "returns all user items when no query is present" do
      get items_path
      expect(response).to be_successful
      expect(response.body).to include("Apple MacBook Pro")
      expect(response.body).to include("Samsung Galaxy")
    end

    it "filters items based on query (HTML request)" do
      get items_path(query: "Apple")
      expect(response).to be_successful
      expect(response.body).to include("Apple MacBook Pro")
      expect(response.body).to include("Apple iPad Air")
      expect(response.body).not_to include("Apple Sold Device")
      expect(response.body).not_to include("Samsung Galaxy")
    end

    it "returns a Turbo Stream response for autocomplete suggestions" do
      get items_path(query: "MacBook"), headers: { "Accept" => "text/vnd.turbo-stream.html" }
      
      expect(response).to be_successful
      expect(response.media_type).to eq "text/vnd.turbo-stream.html"
      
      expect(response.body).to include('<turbo-stream action="update" target="search-results">')
      expect(response.body).to include("Apple MacBook Pro")
      expect(response.body).not_to include("Apple Sold Device")
      expect(response.body).not_to include("Samsung Galaxy")
    end
  end
end
