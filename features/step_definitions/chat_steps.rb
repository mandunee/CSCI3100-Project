Given('a buyer {string} {string} and a seller {string} {string} exist') do |first_name1, last_name1, first_name2, last_name2|
  college = College.find_or_create_by!(name: "Shaw College")
  @buyer = User.create!(first_name: last_name1, last_name: first_name1, email: "#{last_name1.downcase}@example.com", password: "password", college: college)
  @seller = User.create!(first_name: last_name2, last_name: first_name2, email: "#{last_name2.downcase}@example.com", password: "password", college: college)
end

Given('an item {string} exists sold by {string}') do |item_title, seller_name|
  @item = Item.create!(title: item_title, description: "Good condition", price: 50.0, user: @seller, college: @seller.college)
end

Given('a chat room exists between {string} and {string} for {string}') do |buyer_name, seller_name, item_title|
  @chat_room = ChatRoom.create!(item: @item, buyer: @buyer, seller: @seller)
end

Given('I am logged in as {string}') do |first_name|
  user = User.find_by!(first_name: first_name)
  visit new_user_session_path
  fill_in "Email", with: user.email
  fill_in "Password", with: "password"
  click_button "Log in"
  expect(page).to have_content("Signed in successfully.")
end

Given('I am on the chat room page') do
  visit chat_room_path(@chat_room)
end

Then('I should see {string} in the chat window') do |message_content|
  expect(page).to have_css('#messages', text: message_content)
end

Then('I should see {string} exactly {int} time in the chat window') do |message_content, count|
  expect(page).to have_css('#messages .message p', text: message_content, count: count)
end

When('the item {string} is suddenly deleted') do |item_title|
  Item.find_by!(title: item_title).destroy
end

Then('I should be redirected to the inbox') do
  expect(page).to have_current_path(chat_rooms_path)
end

When('I visit the inbox page') do
  visit chat_rooms_path
end

When('{string} comes online') do |first_name|
  Capybara.using_session(first_name) do
    user = User.find_by!(first_name: first_name)
    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Log in"
    expect(page).to have_content("Signed in successfully.")
    visit chat_room_path(@chat_room)
    sleep 2.0 # give ActionCable time to connect
  end
end

When('{string} goes offline') do |first_name|
  Capybara.using_session(first_name) do
    # Devise logout via script or navigating to a sign out page
    page.execute_script("document.querySelector('form.button_to').submit()")
    expect(page).to have_content("Signed out successfully")
    sleep 2.0 # give ActionCable time to disconnect
  end
end

Given('I execute javascript to set a test variable') do
  page.execute_script("window.realTimeTestVar = 'No Refresh Occurred!';")
end

Then('the test variable should still be set') do
  result = page.evaluate_script("window.realTimeTestVar")
  expect(result).to eq('No Refresh Occurred!')
end

Given('{string} is active in the chat room') do |first_name|
  Capybara.using_session(first_name) do
    user = User.find_by!(first_name: first_name)
    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Log in"
    expect(page).to have_content("Signed in successfully.")
    visit chat_room_path(@chat_room)
    expect(page).to have_css('#messages')
    sleep 1.0
  end
end

Given('both {string} and {string} are in the same chat room page') do |first_user, second_user|
  [first_user, second_user].each do |name|
    Capybara.using_session(name) do
      user = User.find_by!(first_name: name)
      visit new_user_session_path
      fill_in "Email", with: user.email
      fill_in "Password", with: "password"
      click_button "Log in"
      expect(page).to have_content("Signed in successfully.")
      visit chat_room_path(@chat_room)
      expect(page).to have_css('#messages')
      sleep 1.0
    end
  end
end

When('{string} leaves the chat room to the inbox') do |first_name|
  Capybara.using_session(first_name) do
    visit chat_rooms_path
    expect(page).to have_current_path(chat_rooms_path)
    sleep 1.0
  end
end

When('{string} sends {string} in the chat room') do |first_name, message|
  user = User.find_by!(first_name: first_name)
  Message.create!(chat_room: @chat_room, user: user, content: message)
end

Then('{string} should see {string} exactly {int} time in the chat window') do |first_name, message, count|
  Capybara.using_session(first_name) do
    expect(page).to have_css('#messages .message p', text: message, count: count, wait: 5)
  end
end

Then('{string} should see {string} in the inbox') do |first_name, text|
  Capybara.using_session(first_name) do
    visit chat_rooms_path
    expect(page).to have_content(text, wait: 5)
  end
end

Then('{string} should have {int} unread in this chat room') do |first_name, count|
  user = User.find_by!(first_name: first_name)
  room = @chat_room.reload

  unread_count = if room.buyer_id == user.id
                   room.unread_count_buyer
                 elsif room.seller_id == user.id
                   room.unread_count_seller
                 else
                   -1
                 end

  expect(unread_count).to eq(count)
end

Then('the latest chat message should be sent by {string}') do |first_name|
  expect(Message.last.user.first_name).to eq(first_name)
end

When('{string} starts typing in the chat room') do |first_name|
  Capybara.using_session(first_name) do
    user = User.find_by!(first_name: first_name)
    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Log in"
    expect(page).to have_content("Signed in successfully.")
    visit chat_room_path(@chat_room)
    fill_in "message_content", with: "H"
    sleep 1.0
  end
end

When('{string} stops typing in the chat room') do |first_name|
  Capybara.using_session(first_name) do
    fill_in "message_content", with: ""
    sleep 2.0
  end
end