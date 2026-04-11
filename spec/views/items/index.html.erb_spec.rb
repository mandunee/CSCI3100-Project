require 'rails_helper'

RSpec.describe "items/index.html.erb", type: :view do
  let(:college) { College.create!(name: 'Test College') }
  let(:seller) { User.create!(email: 'index-seller@test.com', password: 'password', first_name: 'Sam', last_name: 'Seller', college: college) }

  before do
    assign(:items, [
      Item.create!(title: 'Desk Lamp', description: 'Bright lamp', price: 120, state: 'Good', user: seller, college: college),
      Item.create!(title: 'Chair', description: 'Wooden chair', price: 75.5, state: 'Fair', user: seller, college: college)
    ])
  end

  it 'renders the items list with key actions' do
    render

    expect(rendered).to include('My Items')
    expect(rendered).to include('Desk Lamp')
    expect(rendered).to include('Chair')
    expect(rendered).to include('New Item')
    expect(rendered).to include('Show')
    expect(rendered).to include('Edit')
    expect(rendered).to include('Destroy')
    expect(rendered).to include('$120.00')
    expect(rendered).to include('$75.00')
  end
end
