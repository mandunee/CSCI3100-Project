require 'rails_helper'

RSpec.describe 'RegistrationHostelFiltering', type: :request do
  it 'shows only selected college hostels plus university accommodations on sign up page after validation rerender' do
    shaw = College.create!(name: 'Shaw College')
    new_asia = College.create!(name: 'New Asia College')
    kuo_mou_coords = hostel_coordinates('Kuo Mou Hall (High Block)')
    xuesi_coords = hostel_coordinates('Xuesi Hall')
    i_house_coords = hostel_coordinates('International House Block 1')

    Hostel.create!(name: 'Kuo Mou Hall (High Block)', college: shaw, latitude: kuo_mou_coords[:lat], longitude: kuo_mou_coords[:lng])
    Hostel.create!(name: 'Xuesi Hall', college: new_asia, latitude: xuesi_coords[:lat], longitude: xuesi_coords[:lng])
    Hostel.create!(name: 'International House Block 1', college: nil, latitude: i_house_coords[:lat], longitude: i_house_coords[:lng])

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
    kuo_mou_coords = hostel_coordinates('Kuo Mou Hall (High Block)')
    xuesi_coords = hostel_coordinates('Xuesi Hall')
    i_house_coords = hostel_coordinates('International House Block 1')

    Hostel.create!(name: 'Kuo Mou Hall (High Block)', college: shaw, latitude: kuo_mou_coords[:lat], longitude: kuo_mou_coords[:lng])
    Hostel.create!(name: 'Xuesi Hall', college: new_asia, latitude: xuesi_coords[:lat], longitude: xuesi_coords[:lng])
    Hostel.create!(name: 'International House Block 1', college: nil, latitude: i_house_coords[:lat], longitude: i_house_coords[:lng])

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
