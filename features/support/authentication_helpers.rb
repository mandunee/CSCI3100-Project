module AuthenticationHelpers
  def log_in_as(first_name)
    user = User.find_by!(first_name: first_name)

    visit root_path
    if page.has_button?("Log Out", wait: 0)
      click_button "Log Out"
      expect(page).to have_content("Signed out successfully")
    end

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
