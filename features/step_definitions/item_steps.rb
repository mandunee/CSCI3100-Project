Given('a user {string} exists') do |first_name|
  college = College.first || College.create!(name: "Unknown College")
  @user = User.create!(first_name: first_name, last_name: "Doe", email: "#{first_name.downcase}@example.com", password: "password", college: college)
end

When('I visit the new item page') do
  visit new_item_path
end

Given('I have an item titled {string} with price {string}') do |title, price|
  @item = Item.create!(title: title, description: "Description for #{title}", price: price.to_f, user: @user, college: @user.college)
end

Given('the following items exist:') do |table|
  table.hashes.each do |item_hash|
    Item.create!(
      title: item_hash['title'],
      description: item_hash['description'],
      price: item_hash['price'].to_f,
      user: @user,
      college: @user.college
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

Then('I should not see {string}') do |content|
  expect(page).not_to have_content(content)
end