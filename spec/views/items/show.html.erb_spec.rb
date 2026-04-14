require 'rails_helper'

RSpec.describe "items/show.html.erb", type: :view do
  let(:college) { College.create!(name: 'Test College') }
  let(:seller) { User.create!(email: 'show-seller@test.com', password: 'password', first_name: 'Sam', last_name: 'Seller', college: college) }
  let(:buyer) { User.create!(email: 'show-buyer@test.com', password: 'password', first_name: 'Bob', last_name: 'Buyer', college: college) }
  let(:item) { Item.create!(title: 'Desk Lamp', description: 'Bright lamp', price: 120, state: 'Good', user: seller, college: college) }

  before do
    assign(:item, item)
  end

  it 'shows message seller action for signed in non-owner' do
    allow(view).to receive(:user_signed_in?).and_return(true)
    allow(view).to receive(:current_user).and_return(buyer)

    render

    expect(rendered).to include('Desk Lamp')
    expect(rendered).to include('Bright lamp')
    expect(rendered).to include('$120.00')
    expect(rendered).to include('Seller:')
    expect(rendered).to include('Sam')
    expect(rendered).to include('Message Seller')
  end

  it 'shows edit action for signed in owner' do
    allow(view).to receive(:user_signed_in?).and_return(true)
    allow(view).to receive(:current_user).and_return(seller)

    render

    expect(rendered).to include('Edit Item')
    expect(rendered).not_to include('Message Seller')
  end

  it 'embeds current user college fallback coordinates for map routing when available' do
    hostel_coords = hostel_coordinates('Kuo Mou Hall (High Block)')
    fallback_college = College.create!(name: 'Shaw College')
    fallback_hostel = Hostel.create!(name: 'Kuo Mou Hall (High Block)', college: fallback_college, latitude: hostel_coords[:lat], longitude: hostel_coords[:lng])
    viewer = User.create!(email: 'map-fallback@test.com', password: 'password', first_name: 'Faye', last_name: 'Viewer', college: fallback_college, hostel: fallback_hostel)

    allow(view).to receive(:user_signed_in?).and_return(true)
    allow(view).to receive(:current_user).and_return(viewer)

    render

    expect(rendered).to include("data-user-college-lat=\"#{hostel_coords[:lat]}\"")
    expect(rendered).to include("data-user-college-lng=\"#{hostel_coords[:lng]}\"")
  end

  it 'falls back to current user college coordinates when no hostel is set' do
    shaw_coords = college_coordinates('Shaw College')
    fallback_college = College.create!(name: 'Shaw College')
    viewer = User.create!(email: 'map-college-only@test.com', password: 'password', first_name: 'Cole', last_name: 'Viewer', college: fallback_college)

    allow(view).to receive(:user_signed_in?).and_return(true)
    allow(view).to receive(:current_user).and_return(viewer)

    render

    expect(rendered).to include("data-user-college-lat=\"#{shaw_coords[:lat]}\"")
    expect(rendered).to include("data-user-college-lng=\"#{shaw_coords[:lng]}\"")
  end

  it 'leaves college fallback coordinates empty when no signed-in user is available' do
    allow(view).to receive(:user_signed_in?).and_return(false)
    allow(view).to receive(:current_user).and_return(nil)

    render

    expect(rendered).to include('data-user-college-lat=""')
    expect(rendered).to include('data-user-college-lng=""')
  end
end
