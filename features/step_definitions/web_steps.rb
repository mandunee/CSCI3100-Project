Given('I am on the home page') do
  visit root_path
end

Then('I should see {string}') do |content|
  expect(page).to have_content(content)
end

Then('I should see a navigation link to {string}') do |link_text|
  expect(page).to have_link(link_text)
end
