# spec/system/item_map_spec.rb
require 'rails_helper'

# spec/system/item_map_spec.rb
RSpec.describe "Item Show Page Map", type: :system do
  before do
    driven_by(:rack_test)
    map_coords = college_coordinates("Morningside College")
    
    # 1. Ensure college and user exist
    college = College.find_by(name: "Shaw College") || College.create!(name: "Shaw College")
    user = User.find_by(email: "test@example.com") || User.create!(
      email: "test@example.com",
      password: "password",
      first_name: "Test",
      last_name: "User",
      college: college
    )

    # 2. Create the item with BOTH college and a valid state
    @item = Item.create!(
      title: "CUHK Hoodie",
      price: 200,
      latitude: map_coords[:lat],
      longitude: map_coords[:lng],
      status: "Available",
      state: "Brand New", # Check your Item model for the exact allowed string
      user: user,
      college: college    # Add this to satisfy 'College must exist' on the Item
    )
  end

  it "displays the pickup location map with correct coordinates" do
    visit item_path(@item)

    # Verify the map container exists
    expect(page).to have_selector('[data-item-map-target="map"]')

    # Verify the data attributes are set correctly
    map_div = find('[data-item-map-target="map"]')
    expect(map_div['data-lat']).to eq(@item.latitude.to_s)
    expect(map_div['data-lng']).to eq(@item.longitude.to_s)
    expect(map_div['data-title']).to eq("CUHK Hoodie")
  end


  it "prepares the map for pathfinding with directions markers" do
    visit item_path(@item)

   # Verify the map div has the necessary data for the Directions API
   map_div = find('[data-item-map-target="map"]')
   expect(map_div['data-lat']).to eq(@item.latitude.to_s)
   expect(map_div['data-lng']).to eq(@item.longitude.to_s)

   # Verify the walking time placeholder exists for the JS to fill
   expect(page).to have_css('[data-item-map-target="walkingTime"]', text: /Detecting your location/)
  end

end