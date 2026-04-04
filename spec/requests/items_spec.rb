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

  describe ".search_by_keyword" do
    it "finds items by fuzzy matching, prefix, and description" do
      college = College.create!(name: "Test College")
      seller = User.create!(email: "seller@test.com", password: "password", first_name: "John", last_name: "Doe", college: college)

      target_item = Item.create!(title: "Psychology Textbook", description: "Almost new", price: 100, user: seller, college: college)
      other_item = Item.create!(title: "Linear Algebra", description: "Math book", price: 80, user: seller, college: college)

      expect(Item.search_by_keyword("Pychology")).to include(target_item)
      expect(Item.search_by_keyword("Pychology")).not_to include(other_item)

      expect(Item.search_by_keyword("Psy")).to include(target_item)

      expect(Item.search_by_keyword("Almost")).to include(target_item)
    end
  end
end