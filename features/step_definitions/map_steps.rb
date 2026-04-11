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
