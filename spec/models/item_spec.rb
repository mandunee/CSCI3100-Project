require 'rails_helper'

RSpec.describe Item, type: :model do
  it "belongs to a user and requires title and price" do
    college = College.create!(name: "Test College")
    seller = User.create!(email: "seller@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)
    
    empty_item = Item.new(user: seller, college: college)
    expect(empty_item).not_to be_valid

    invalid_price = Item.new(title: "Pen", price: -5, user: seller, college: college)
    expect(invalid_price).not_to be_valid

    valid_item = Item.new(title: "Pen", price: 2, user: seller, college: college)
    expect(valid_item).to be_valid
  end
end
