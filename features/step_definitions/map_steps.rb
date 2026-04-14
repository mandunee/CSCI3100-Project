Then('I should see the map') do
  expect(page).to have_css('[data-item-map-target="map"]', visible: :all)
end

Given('an item {string} exists with coordinates {float}, {float}') do |title, lat, lng|
  # Ensure a college exists for the user/item
  college = College.find_by(name: "Shaw College") || College.create!(name: "Shaw College")
  
  # Ensure a user exists to own the item
  user = User.find_by(email: "tester@cuhk.edu.hk") || User.create!(
    email: "tester@cuhk.edu.hk",
    password: "password",
    first_name: "Map",
    last_name: "Tester",
    college: college
  )

  # Create the item with BOTH user and college
  @item = Item.create!(
    title: title,
    price: 100,
    latitude: lat,
    longitude: lng,
    status: 'Available',
    state: 'Brand New',
    user: user,
    college: college
  )
end

When('I am on the details page for {string}') do |title|
  item = Item.find_by!(title: title)
  visit item_path(item)
end
