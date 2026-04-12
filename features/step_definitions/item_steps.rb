Given('a user {string} exists') do |first_name|
  college = College.first || College.create!(name: "Unknown College")
  @user = User.create!(first_name: first_name, last_name: "Doe", email: "#{first_name.downcase}@example.com", password: "password", college: college)
end

When('I visit the new item page') do
  visit new_item_path
end

When('I choose {string} for {string}') do |value, _field_name|
  choose(value)
end

Given('I have an item titled {string} with price {string}') do |title, price|
  @item = Item.create!(title: title, description: "Description for #{title}", price: price.to_f, state: "Good", user: @user, college: @user.college)
end

Given('the following items exist:') do |table|
  # Ensure @user exists for the background context
  @user ||= User.first || step('a user "Default"') 
  
  table.hashes.each do |item_hash|
    Item.create!(
      title: item_hash['title'],
      description: item_hash['description'] || "Standard description",
      price: item_hash['price'].to_f,
      state: item_hash['state'] || "Good",
      status: item_hash['status'] || "available", # Common required field
      user: @user,
      college: @user.college # Crucial: Fixes the 'College must exist' error
    )
  end
end


When('I am on the item page for {string}') do |title|
  item = Item.find_by!(title: title)
  visit item_path(item)
end

When('I am on the items page') do
  visit items_path
end

When('I fill in {string} with {int} characters') do |field_name, character_count|
  fill_in field_name, with: "X" * character_count
end

Then('{string} should have a max length of {string}') do |field_name, expected_max_length|
  field = find_field(field_name)
  expect(field[:maxlength]).to eq(expected_max_length)
end

Then('I should not see {string}') do |content|
  expect(page).not_to have_content(content)
end

Given('I am on the Create New Item page') do
  visit new_item_path
end

When('I attach the file {string} to {string}') do |file_path, field_name|
  absolute_path = Rails.root.join(file_path)

  if has_field?(field_name, type: 'file', visible: :all)
    attach_file(field_name, absolute_path, visible: false)
  else
    attach_file("item[images][]", absolute_path, visible: false)
  end
end

Then('I should be on the item page') do
  expect(current_path).to match(/\/items\/\d+/)
end

Then('I should see an image attached to the item') do
  created_item = Item.order(:created_at).last
  expect(created_item.images).to be_attached
  expect(page).to have_css('img', minimum: 1, visible: :all)
end

Then('I should remain on the Create New Item page') do
  expect(page).to have_content('New Listing')
  expect(page).to have_button('Create Listing')
end

Then('an item titled {string} should not exist') do |title|
  expect(Item.exists?(title: title)).to be(false)
end

When('I type {string} into the search box') do |query|
  search_input = find('input[data-search-target="input"]')
  search_input.set(query)
  page.execute_script("arguments[0].dispatchEvent(new Event('input', { bubbles: true }));", search_input)
end

Then('I should see a search dropdown containing {string}') do |content|
  expect(page).to have_css('#search-results:not(.hidden)', wait: 10)
  
  within('#search-results') do
    expect(page).to have_content(content)
  end
end

Then('I should see {string} in the search dropdown') do |content|
  within('#search-results') do
    expect(page).to have_content(content)
  end
end

Then('I should not see {string} in the search dropdown') do |content|
  within('#search-results') do
    expect(page).not_to have_content(content)
  end
end

Then('the search dropdown should be hidden') do
  expect(page).to have_css('#search-results.hidden', visible: :all, wait: 5)
end