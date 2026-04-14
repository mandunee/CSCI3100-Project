Then('I should see the map') do
  expect(page).to have_css('[data-item-map-target="map"]', visible: :all)
end

Given('an item {string} exists with college coordinates for {string}') do |title, college_name|
  coords = HostelCoordinates::COLLEGES.fetch(college_name)

  college = College.find_by(name: college_name) || College.create!(name: college_name)
  user = User.find_by(email: "tester@cuhk.edu.hk") || User.create!(
    email: "tester@cuhk.edu.hk",
    password: "password",
    first_name: "Map",
    last_name: "Tester",
    college: college
  )

  @item = Item.create!(
    title: title,
    price: 100,
    latitude: coords[:lat],
    longitude: coords[:lng],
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
