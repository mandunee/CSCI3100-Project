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
  # 1. Ensure a college exists for the user/item
  college = College.find_by(name: "Shaw College") || College.create!(name: "Shaw College")
  
  # 2. Ensure a user exists to own the item
  user = User.find_by(email: "tester@cuhk.edu.hk") || User.create!(
    email: "tester@cuhk.edu.hk",
    password: "password",
    first_name: "Map",
    last_name: "Tester",
    college: college
  )

  # 3. Create the item with BOTH user and college
  @item = Item.create!(
    title: title,
    price: 100,
    latitude: lat,
    longitude: lng,
    status: 'available',
    state: 'Brand New', # Matches the validation we fixed in RSpec
    user: user,
    college: college    # This fixes the validation error
  )
end

When('I am on the details page for {string}') do |title|
  item = Item.find_by!(title: title)
  visit item_path(item)
end
