module AuthenticationHelpers
  def log_in_as(first_name)
    user = User.find_by!(first_name: first_name)
    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Log in"
    expect(page).to have_content("Signed in successfully.")
  end

  def open_chat_room_as(first_name)
    log_in_as(first_name)
    visit chat_room_path(@chat_room)
    expect(page).to have_css('#messages')
  end
end

World(AuthenticationHelpers)
