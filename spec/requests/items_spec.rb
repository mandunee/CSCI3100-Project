require 'rails_helper'

RSpec.describe "Items", type: :request do
  let(:college) { College.create!(name: "Test College") }
  let(:profile_hostel_coords) { hostel_coordinates("Kuo Mou Hall (High Block)") }
  let(:hostel) { Hostel.create!(name: "Profile Hostel", college: college, latitude: profile_hostel_coords[:lat], longitude: profile_hostel_coords[:lng]) }
  let(:seller) { User.create!(email: "seller@test.com", password: "password", first_name: "Seller", last_name: "User", college: college) }
  let(:other_user) { User.create!(email: "other@test.com", password: "password", first_name: "Other", last_name: "User", college: college) }
  let(:item) { Item.create!(title: "Test Item", description: "Test", price: 100, state: "Good", user: seller, college: college) }

  context "without authentication" do
    it "GET /items redirects to login" do
      get items_path
      expect(response).to be_redirect
      expect(response.location).to include("sign_in")
    end
  end

  context "with authentication" do
    before { sign_in seller }

    it "POST /items defaults hostel from user profile when hostel is not provided" do
      seller.update!(hostel: hostel)

      post items_path, params: {
        item: {
          title: "Hostel Default Item",
          price: 380,
          description: "Defaults profile hostel",
          state: "Good"
        }
      }

      expect(response).to be_redirect
      created_item = Item.last
      expect(created_item.latitude).to eq(profile_hostel_coords[:lat])
      expect(created_item.longitude).to eq(profile_hostel_coords[:lng])
    end

    it "GET /items/new returns success" do
      get new_item_path

      expect(response).to have_http_status(:success)
    end

    it "GET /items returns success and lists user's items" do
      item
      get items_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Test Item")
    end

    it "GET /items filters user's items by query" do
      Item.create!(title: "Calculus Textbook", description: "Math", price: 150, state: "Good", user: seller, college: college)
      Item.create!(title: "Physics Textbook", description: "Science", price: 200, state: "Fair", user: other_user, college: college)

      get items_path(query: "Calculus")
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Calculus Textbook")
      expect(response.body).not_to include("Physics Textbook")
    end

    it "GET /items/:id renders wrapping styles for long title and description" do
      long_title = "T" * Item::TITLE_MAX_LENGTH
      long_description = "D" * Item::DESCRIPTION_MAX_LENGTH
      long_item = Item.create!(
        title: long_title,
        description: long_description,
        price: 120,
        state: "Good",
        user: seller,
        college: college,
        status: "Available"
      )

      get item_path(long_item)

      expect(response).to have_http_status(:success)
      expect(response.body).to include('id="item-title"')
      expect(response.body).to include('class="text-2xl font-bold text-gray-900 leading-tight break-words"')
      expect(response.body).to include('id="item-description"')
      expect(response.body).to include('class="text-gray-600 text-sm leading-relaxed mt-3 mb-4 whitespace-pre-wrap break-words"')
    end

    it "POST /items creates an item and assigns ownership" do
      expect do
        post items_path, params: { item: { title: "New Laptop", price: 500, description: "Gaming", state: "Good" } }
      end.to change(Item, :count).by(1)

      expect(response).to be_redirect
      expect(Item.last.user).to eq(seller)
      expect(Item.last.college).to eq(college)
      expect(Item.last.status).to eq("Available")
    end

    it "POST /items rejects title longer than the configured maximum" do
      long_title = "T" * (Item::TITLE_MAX_LENGTH + 1)

      expect do
        post items_path, params: { item: { title: long_title, price: 500, description: "Gaming", state: "Good" } }
      end.not_to change(Item, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Title is too long (maximum is #{Item::TITLE_MAX_LENGTH} characters)")
    end

    it "POST /items rejects description longer than the configured maximum" do
      long_description = "D" * (Item::DESCRIPTION_MAX_LENGTH + 1)

      expect do
        post items_path, params: { item: { title: "Valid Title", price: 500, description: long_description, state: "Good" } }
      end.not_to change(Item, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Description is too long (maximum is #{Item::DESCRIPTION_MAX_LENGTH} characters)")
    end

    it "POST /items rejects creation when state is not selected" do
      expect do
        post items_path, params: { item: { title: "No State Item", price: 120, description: "Missing condition" } }
      end.not_to change(Item, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("State can&#39;t be blank")
    end

    it "POST /items rejects creation when state is invalid" do
      expect do
        post items_path, params: { item: { title: "Invalid State Item", price: 120, description: "Invalid condition", state: "Excellent" } }
      end.not_to change(Item, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("State is not included in the list")
    end

    it "POST /items rejects price greater than the configured maximum" do
      expect do
        post items_path, params: { item: { title: "Expensive Item", price: Item::PRICE_MAX + 1, description: "Too expensive", state: "Good" } }
      end.not_to change(Item, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Price must be less than or equal to #{Item::PRICE_MAX}")
    end

    it "DELETE /items/:id destroys own item" do
      item
      expect do
        delete item_path(item)
      end.to change(Item, :count).by(-1)
    end

    it "DELETE /items/:id returns turbo stream with updated my-items list" do
      item

      expect do
        delete item_path(item), headers: { "ACCEPT" => "text/vnd.turbo-stream.html" }
      end.to change(Item, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("target=\"items-list\"")
      expect(response.body).to include("No listings yet")
      expect(response.body).not_to include("Test Item")
    end

    it "prevents deleting another user's item" do
      other_item = Item.create!(title: "Other Item", description: "Not mine", price: 50, state: "Good", user: other_user, college: college)
      
      expect do
        delete item_path(other_item)
      end.not_to change(Item, :count)

      expect(response).to be_redirect
      expect(response.location).to include("items")
    end

    it "POST /items creates an item with uploaded image successfully" do
      image_file = fixture_file_upload('spec/fixtures/files/macbook.jpg', 'image/jpeg')
      expect do
        post items_path, params: { item: { title: "Used Macbook Pro", price: 8000, description: "Good condition", state: "Like New", images: [image_file]}}
      end.to change(Item, :count).by(1)

      expect(response).to be_redirect
      expect(Item.last.user).to eq(seller)

      created_item = Item.last
      expect(created_item.images).to be_attached
      expect(created_item.images.first.filename.to_s).to eq('macbook.jpg')
    end

    it "PATCH /items/:id rejects title longer than the configured maximum" do
      item
      long_title = "T" * (Item::TITLE_MAX_LENGTH + 1)

      patch item_path(item), params: { item: { title: long_title, description: item.description, price: item.price, state: item.state } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Title is too long (maximum is #{Item::TITLE_MAX_LENGTH} characters)")
      expect(item.reload.title).to eq("Test Item")
    end

    it "PATCH /items/:id rejects description longer than the configured maximum" do
      item
      long_description = "D" * (Item::DESCRIPTION_MAX_LENGTH + 1)

      patch item_path(item), params: { item: { title: item.title, description: long_description, price: item.price, state: item.state } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Description is too long (maximum is #{Item::DESCRIPTION_MAX_LENGTH} characters)")
      expect(item.reload.description).to eq("Test")
    end

    it "PATCH /items/:id rejects invalid state" do
      item

      patch item_path(item), params: { item: { title: item.title, description: item.description, price: item.price, state: "Excellent" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("State is not included in the list")
      expect(item.reload.state).to eq("Good")
    end

    it "PATCH /items/:id rejects price greater than the configured maximum" do
      item

      patch item_path(item), params: { item: { title: item.title, description: item.description, price: Item::PRICE_MAX + 1, state: item.state } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Price must be less than or equal to #{Item::PRICE_MAX}")
      expect(item.reload.price).to eq(100)
    end

    it "PATCH /items/:id ignores status params outside chat-room flow" do
      item.update!(status: "Available", reserved_at: nil)

      patch item_path(item), params: {
        item: {
          title: item.title,
          description: item.description,
          price: item.price,
          state: item.state,
          status: "Sold"
        }
      }

      expect(response).to be_redirect
      expect(item.reload.status).to eq("Available")
      expect(item.reserved_at).to be_nil
    end

    it "DELETE /items/:id/delete_image/:image_id purges the selected image" do
      image_file = fixture_file_upload('spec/fixtures/files/macbook.jpg', 'image/jpeg')
      item.images.attach(image_file)
      attachment_id = item.images.first.id

      expect do
        delete delete_image_item_path(item, image_id: attachment_id)
      end.to change(ActiveStorage::Attachment, :count).by(-1)

      expect(response).to be_redirect
      expect(response.location).to include(edit_item_path(item))
    end

    it "prevents deleting an image from another user's item (IDOR protection)" do
      image_file = fixture_file_upload('spec/fixtures/files/macbook.jpg', 'image/jpeg')
      other_item = Item.create!(title: "Other Item", description: "Not mine", price: 50, state: "Good", user: other_user, college: college)
      other_item.images.attach(image_file)
      attachment_id = other_item.images.first.id

      expect do
        delete delete_image_item_path(other_item, image_id: attachment_id)
      end.not_to change(ActiveStorage::Attachment, :count)

      expect(response).to be_redirect
      expect(response.location).to include(items_path)
    end

    it "redirects when trying to edit another user's item" do
      other_item = Item.create!(title: "Other Item", description: "Not mine", price: 50, state: "Good", user: other_user, college: college)

      get edit_item_path(other_item)

      expect(response).to be_redirect
      expect(response.location).to include(items_path)
    end
  end
end

