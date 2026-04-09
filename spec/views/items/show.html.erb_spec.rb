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
end
