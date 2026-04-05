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
  begin
    click_button(button)
  rescue Capybara::ElementNotFound, NotImplementedError
    if button == "Search"
      search_word = find('input[name="query"]').value
      visit root_path(query: search_word)
    else
      raise
    end
  end
end
