require "timeout"
require "json"

Given('a buyer {string} {string} and a seller {string} {string} exist') do |first_name1, last_name1, first_name2, last_name2|
  college = College.find_or_create_by!(name: "Shaw College")
  @buyer = User.create!(first_name: last_name1, last_name: first_name1, email: "#{last_name1.downcase}@example.com", password: "password", college: college)
  @seller = User.create!(first_name: last_name2, last_name: first_name2, email: "#{last_name2.downcase}@example.com", password: "password", college: college)
end

Given('an item {string} exists sold by {string}') do |item_title, seller_name|
  @item = Item.create!(title: item_title, description: "Good condition", price: 50.0, state: "Good", user: @seller, college: @seller.college)
end

Given('an item with {int} character title exists sold by {string}') do |length, _seller_name|
  long_title = "T" * length
  @item = Item.create!(title: long_title, description: "Good condition", price: 50.0, state: "Good", user: @seller, college: @seller.college)
end

Given('a chat room exists between {string} and {string} for {string}') do |buyer_name, seller_name, item_title|
  @chat_room = ChatRoom.create!(item: @item, buyer: @buyer, seller: @seller)
end

Given('a chat room exists between {string} and {string} for the long title item') do |_buyer_name, _seller_name|
  @chat_room = ChatRoom.create!(item: @item, buyer: @buyer, seller: @seller)
end

Given('I am logged in as {string}') do |first_name|
  log_in_as(first_name)
end

Given('I am on the chat room page') do
  visit chat_room_path(@chat_room)
end

Given('{string} is on the inbox page') do |first_name|
  Capybara.using_session(first_name) do
    log_in_as(first_name)
    visit chat_rooms_path
    expect(page).to have_content("Inbox")
  end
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

When('I type {string} and press Enter in the chat input') do |content|
  field = find('#message_content')
  field.send_keys(content)
  field.send_keys(:enter)
end

When('I type {string} then press Shift+Enter then type {string} in the chat input') do |first_line, second_line|
  field = find('#message_content')
  field.send_keys(first_line)
  field.send_keys([:shift, :enter])
  field.send_keys(second_line)
end

Then('the chat input should contain {string}') do |value|
  actual_value = find('#message_content').value
  expected_value = value.gsub('\\n', "\n")
  expect(actual_value).to eq(expected_value)
end

When('I record the chat input height') do
  @initial_chat_input_height = page.evaluate_script("document.getElementById('message_content').clientHeight")
end

When('I type multiline content in the chat input') do
  field = find('#message_content')
  field.send_keys("line one")
  field.send_keys([:shift, :enter])
  field.send_keys("line two")
  field.send_keys([:shift, :enter])
  field.send_keys("line three")
end

Then('the chat input height should increase') do
  current_height = page.evaluate_script("document.getElementById('message_content').clientHeight")
  expect(current_height).to be > @initial_chat_input_height
end

When('I visit the inbox page') do
  visit chat_rooms_path
end

When('{string} comes online') do |first_name|
  Capybara.using_session(first_name) do
    open_chat_room_as(first_name)
    user = User.find_by!(first_name: first_name)
    Timeout.timeout(10) do
      until user.reload.online?
        sleep 0.1
      end
    end
  end
end

When('{string} goes offline') do |first_name|
  Capybara.using_session(first_name) do
    # Devise logout via script or navigating to a sign out page
    page.execute_script("document.querySelector('form.button_to').submit()")
    expect(page).to have_content("Signed out successfully")
    user = User.find_by!(first_name: first_name)
    Timeout.timeout(10) do
      while user.reload.online?
        sleep 0.1
      end
    end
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
    open_chat_room_as(first_name)
    expect(page).to have_css('#messages')
    sleep 1.0
  end
end

Given('both {string} and {string} are in the same chat room page') do |first_user, second_user|
  [first_user, second_user].each do |name|
    Capybara.using_session(name) do
      open_chat_room_as(name)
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

When('{string} navigates to the inbox page') do |first_name|
  Capybara.using_session(first_name) do
    page.execute_script("Turbo.visit('#{chat_rooms_path}')")
    expect(page).to have_current_path(chat_rooms_path)
    sleep 1.0
  end
end

When('{string} sends {string} in the chat room') do |first_name, message|
  user = User.find_by!(first_name: first_name)
  Message.create!(chat_room: @chat_room, user: user, content: message)
end

When('I submit a message create request with content {string} for the current chat room') do |content|
  page.driver.submit(:post, chat_room_messages_path(@chat_room), {
    message: { content: content }
  })
end

When('{string} starts a new chat room for {string}') do |first_name, item_title|
  Capybara.using_session(first_name) do
    log_in_as(first_name)
    visit item_path(Item.find_by!(title: item_title))
    click_button "Message Seller"
  end
end

Given('{string} opens the chat room for {string} as buyer') do |first_name, item_title|
  Capybara.using_session(first_name) do
    log_in_as(first_name)
    user = User.find_by!(first_name: first_name)
    item = Item.find_by!(title: item_title)
    room = ChatRoom.find_by!(item: item, buyer: user)
    visit chat_room_path(room)
    expect(page).to have_css('#messages')
  end
end

Given('{string} opens the chat room for {string} with buyer {string}') do |seller_name, item_title, buyer_name|
  Capybara.using_session(seller_name) do
    log_in_as(seller_name)
    item = Item.find_by!(title: item_title)
    buyer = User.find_by!(first_name: buyer_name)
    room = ChatRoom.find_by!(item: item, buyer: buyer)
    visit chat_room_path(room)
    expect(page).to have_css('#messages')
  end
end

When('{string} confirms and presses {string}') do |first_name, button|
  Capybara.using_session(first_name) do
    unless page.has_button?(button, wait: 0.5)
      find('summary[data-status-menu-trigger="true"]', wait: 5).click
    end

    accept_confirm do
      click_button(button)
    end
  end
end

When('I submit a chat room create request for {string}') do |item_title|
  item = Item.find_by!(title: item_title)
  page.driver.submit(:post, chat_rooms_path, { item_id: item.id })
end

When('I directly visit the current chat room URL') do
  visit chat_room_path(@chat_room)
end

When('I request unread snapshot JSON') do
  page.driver.get(unread_snapshot_chat_rooms_path(format: :json))
end

When('I mark the current chat room as read via endpoint') do
  page.driver.submit(:patch, mark_read_chat_room_path(@chat_room), {})
end

Then('the response status should be {int}') do |status_code|
  expect(page.status_code).to eq(status_code)
end

Then('the response JSON should contain key {string}') do |key|
  json = JSON.parse(page.body)
  expect(json).to have_key(key)
end

Then('{string} should have exactly {int} chat room for {string}') do |first_name, expected_count, item_title|
  user = User.find_by!(first_name: first_name)
  item = Item.find_by!(title: item_title)

  count = ChatRoom.where(item: item, buyer: user, seller: item.user).count
  expect(count).to eq(expected_count)
end

Then('{string} should see {string} in the current page') do |first_name, text|
  Capybara.using_session(first_name) do
    expect(page).to have_content(text, wait: 5)
  end
end

Then('the raw HTML should include {string}') do |text|
  expect(page.html).to include(text)
end

Then('the raw HTML should not include {string}') do |text|
  expect(page.html).not_to include(text)
end

Then('{string} should see {string}') do |first_name, text|
  Capybara.using_session(first_name) do
    expect(page).to have_content(text, wait: 5)
  end
end

Then('{string} should not see {string}') do |first_name, text|
  Capybara.using_session(first_name) do
    expect(page).to have_no_content(text, wait: 5)
  end
end

Then('the status actions trigger should be non-wrapping') do
  trigger = find('summary[data-status-menu-trigger="true"]', wait: 5)
  expect(trigger[:class]).to include('whitespace-nowrap')
end

Then('the chat item title should be truncated') do
  title = find('#chat-item-title', wait: 5)
  expect(title[:class]).to include('truncate')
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

Then('the current chat room should have {int} messages') do |count|
  expect(@chat_room.messages.reload.count).to eq(count)
end

Then('the latest chat message should be sent by {string}') do |first_name|
  expect(Message.last.user.first_name).to eq(first_name)
end

When('typing from {string} is broadcast in the chat room') do |first_name|
  user = User.find_by!(first_name: first_name)

  ActionCable.server.broadcast("typing_room_#{@chat_room.id}", {
    typing: true,
    user_id: user.id,
    user_name: user.first_name
  })
end

When('{string} types but does not send in the chat room') do |first_name|
  Capybara.using_session(first_name) do
    unless page.has_css?('#messages', wait: 1) && page.has_field?('message_content', wait: 1)
      open_chat_room_as(first_name)
    end

    field = find('#message_content')
    field.send_keys('draft message')
  end
end

When('{string} pauses for {int} seconds') do |_first_name, seconds|
  sleep seconds
end

When('{string} types and immediately navigates to the inbox page') do |first_name|
  Capybara.using_session(first_name) do
    unless page.has_css?('#messages', wait: 1) && page.has_field?('message_content', wait: 1)
      open_chat_room_as(first_name)
    end

    field = find('#message_content')
    field.send_keys('q')
    page.execute_script("Turbo.visit('#{chat_rooms_path}')")
    expect(page).to have_current_path(chat_rooms_path)
  end
end

When('{string} starts typing in the chat room') do |first_name|
  Capybara.using_session(first_name) do
    unless page.has_css?('#messages', wait: 1) && page.has_field?('message_content', wait: 1)
      open_chat_room_as(first_name)
    end
    find('#message_content').send_keys('H')
    sleep 1.0
  end
end

When('{string} stops typing in the chat room') do |first_name|
  Capybara.using_session(first_name) do
    unless page.has_css?('#messages', wait: 1) && page.has_field?('message_content', wait: 1)
      open_chat_room_as(first_name)
    end
    field = find('#message_content')
    field.native.clear
    field.send_keys('')
    sleep 2.0
  end
end