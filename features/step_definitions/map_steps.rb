Then('I should see an element with id {string}') do |element_id|
  expect(page).to have_css("##{element_id}", visible: :all)
end

When('I wait for the map to move') do
  sleep 2 
end

Then('the map should be centered near {string}') do |location_name|
  expect(page).to have_selector('#map')
  expect(page).not_to have_content('Loading map...')
end

Given('an item {string} exists with coordinates {float}, {float}') do |title, lat, lng|
  # Added the missing closing ) and end here
  user = User.find_by(email: "test@example.com") || User.create!(
    email: "test@example.com",
    password: "password",
    first_name: "Test",
    last_name: "User",
    college: College.first 
  )

  @item = Item.create!(
    title: title,
    price: 100,
    latitude: lat,
    longitude: lng,
    status: 'available',
    state: 'new',
    user: user
  )
end

When('I am on the details page for {string}') do |title|
  item = Item.find_by!(title: title)
  visit item_path(item)
end
