# spec/system/item_map_spec.rb
require 'rails_helper'

RSpec.describe "Item Show Page Map", type: :system do
  before do
    driven_by(:rack_test) # fast attribute checks

    # Create a user if required (adjust based on your User model/factories)
    user = User.create!(
      email: "test@example.com",
      password: "password",
      first_name: "Test",
      last_name: "User"
    )

    @item = Item.create!(
      title: "CUHK Hoodie",
      price: 200,
      latitude: 22.4192,
      longitude: 114.2068,
      status: "available",
      state: "new",
      user: user
    )
  end

  it "displays the pickup location map with correct coordinates" do
    visit item_path(@item)

    # Verify the map container exists
    expect(page).to have_selector('#single-item-map')

    # Verify the data attributes are set correctly
    map_div = find('#single-item-map')
    expect(map_div['data-lat']).to eq("22.4192")
    expect(map_div['data-lng']).to eq("114.2068")
    expect(map_div['data-title']).to eq("CUHK Hoodie")
  end
end
