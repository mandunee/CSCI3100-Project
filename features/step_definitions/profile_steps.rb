Given('a registered user {string} {string} with email {string} and password {string} at college {string} exists') do |first_name, last_name, email, password, college_name|
  college = College.find_or_create_by!(name: college_name)

  User.find_or_create_by!(email: email) do |user|
    user.first_name = first_name
    user.last_name = last_name
    user.password = password
    user.college = college
  end
end

Given('I am signed in with email {string} and password {string}') do |email, password|
  visit new_user_session_path
  fill_in 'Email', with: email
  fill_in 'Password', with: password
  click_button 'Log in'

  expect(page).to have_content('Signed in successfully.')
end

When('I click the profile avatar') do
  find('[data-testid="profile-avatar-link"]').click
end

Then('{string} should be required') do |field_name|
  field = find_field(field_name)
  expect(field[:required]).to eq('required')
end
