require 'rails_helper'

RSpec.describe ChatRoomsHelper, type: :helper do
  let(:college) { College.create!(name: 'Test College') }
  let(:seller) { User.create!(email: 'seller-helper@test.com', password: 'password', first_name: 'Sam', last_name: 'Seller', college: college) }
  let(:buyer) { User.create!(email: 'buyer-helper@test.com', password: 'password', first_name: 'Bob', last_name: 'Buyer', college: college) }
  let(:item) { Item.create!(title: 'Desk Lamp', description: 'Bright lamp', price: 120, state: 'Good', user: seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }

  describe '#chat_partner_label' do
    it 'shows seller label when current user is buyer' do
      expect(helper.chat_partner_label(chat_room, buyer)).to eq('Sam (Seller)')
    end

    it 'shows buyer label when current user is seller' do
      expect(helper.chat_partner_label(chat_room, seller)).to eq('Bob (Buyer)')
    end
  end
end
