Then('I should see an element with id {string}') do |element_id|
  expect(page).to have_css("##{element_id}", visible: :all)
end
