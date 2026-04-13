require 'rails_helper'

RSpec.describe "chat_rooms/_item_status_banner.html.erb", type: :view do
  let(:college) { College.create!(name: "Test College") }
  let(:seller) { User.create!(email: "seller-badge@test.com", password: "password", first_name: "Sam", last_name: "Seller", college: college) }

  it "renders sold badge with hover tooltip warning" do
    sold_item = Item.create!(title: "Lamp", description: "Desc", price: 80, state: "Good", status: "Sold", user: seller, college: college)

    render partial: "chat_rooms/item_status_banner", locals: { item: sold_item }

    expect(rendered).to include("id=\"item-status-badge\"")
    expect(rendered).to include("Sold")
    expect(rendered).to include("title=&quot;Sold listings are locked and cannot be changed.&quot;")
  end

  it "renders available badge without sold tooltip" do
    available_item = Item.create!(title: "Chair", description: "Desc", price: 40, state: "Good", status: "Available", user: seller, college: college)

    render partial: "chat_rooms/item_status_banner", locals: { item: available_item }

    expect(rendered).to include("id=\"item-status-badge\"")
    expect(rendered).to include("Available")
    expect(rendered).not_to include("Sold listings are locked and cannot be changed.")
  end
end
