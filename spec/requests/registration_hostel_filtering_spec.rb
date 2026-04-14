require 'rails_helper'

RSpec.describe 'RegistrationHostelFiltering', type: :request do
  it 'shows only selected college hostels plus university accommodations on sign up page after validation rerender' do
    shaw = College.create!(name: 'Shaw College')
    new_asia = College.create!(name: 'New Asia College')

    Hostel.create!(name: 'Kuo Mou Hall (High Block)', college: shaw, latitude: 22.4234, longitude: 114.2018)
    Hostel.create!(name: 'Xuesi Hall', college: new_asia, latitude: 22.4211, longitude: 114.2091)
    Hostel.create!(name: 'International House Block 1', college: nil, latitude: 22.4232, longitude: 114.2044)

    post user_registration_path, params: {
      user: {
        first_name: 'Filter',
        last_name: 'Tester',
        college_id: shaw.id,
        hostel_id: nil,
        email: '',
        password: 'password123',
        password_confirmation: 'password123'
      }
    }

    expect(response).to have_http_status(:unprocessable_content)
    body = response.body

    expect(body).to include('Kuo Mou Hall (High Block)')
    expect(body).not_to include('<optgroup label="New Asia College">')
    expect(body).to include('University Accommodations')
    expect(body).to include('data-hostel-options-by-college=')
    expect(body).to include('Xuesi Hall')
  end

  it 'shows only user college hostels plus university accommodations on profile page' do
    shaw = College.create!(name: 'Shaw College')
    new_asia = College.create!(name: 'New Asia College')

    Hostel.create!(name: 'Kuo Mou Hall (High Block)', college: shaw, latitude: 22.4234, longitude: 114.2018)
    Hostel.create!(name: 'Xuesi Hall', college: new_asia, latitude: 22.4211, longitude: 114.2091)
    Hostel.create!(name: 'International House Block 1', college: nil, latitude: 22.4232, longitude: 114.2044)

    user = User.create!(
      first_name: 'Filter',
      last_name: 'Tester',
      email: 'filter-request@link.cuhk.edu.hk',
      password: 'password123',
      college: shaw
    )

    sign_in user

    get edit_user_registration_path

    expect(response).to have_http_status(:success)
    body = response.body

    expect(body).to include('Kuo Mou Hall (High Block)')
    expect(body).not_to include('<optgroup label="New Asia College">')
    expect(body).to include('University Accommodations')
    expect(body).to include('data-hostel-options-by-college=')
    expect(body).to include('Xuesi Hall')
  end
end
