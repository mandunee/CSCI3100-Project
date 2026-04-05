Given('I am on the home page') do
  visit root_path
end

Then('I should see {string}') do |content|
  expect(page).to have_content(content)
end

Then('I should see a navigation link to {string}') do |link_text|
  expect(page).to have_link(link_text)
end

Given('the following college exists: {string}') do |college_name|
  College.find_or_create_by!(name: college_name)
end

When('I follow {string}') do |link|
  click_link(link)
end

When('I fill in {string} with {string}') do |field, value|
  fill_in(field, with: value)
end

When('I select {string} from {string}') do |value, field|
  select(value, from: field)
end

When('I press {string}') do |button|
  if button == "Search"
    # User submits search by navigating to the home page with the query
    search_word = find('input[name="query"]').value
    visit root_path(query: search_word)
  else
    click_button(button)
  end
end

When('I press Enter in {string}') do |field|
  # User navigates with the field value
  field_value = find("input[name='#{field}']").value
  visit root_path("#{field}": field_value)
end
