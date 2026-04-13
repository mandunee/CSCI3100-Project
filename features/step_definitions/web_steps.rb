Given('I am on the home page') do
  visit root_path
end

Then('I should see {string}') do |content|
  expect(page).to have_content(content, wait: 10)
end

Then('I should see either {string} or {string}') do |first, second|
  has_first = page.has_content?(first, wait: 10)
  has_second = has_first ? false : page.has_content?(second, wait: 10)

  expect(has_first || has_second).to be(true), "expected to see either '#{first}' or '#{second}', but saw neither"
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

When('I confirm and press {string}') do |button|
  accept_confirm do
    click_button(button)
  end
end
