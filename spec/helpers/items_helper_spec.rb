require 'rails_helper'

RSpec.describe ItemsHelper, type: :helper do
  describe '#item_price' do
    it 'formats integer-like values with two decimal places' do
      expect(helper.item_price(120)).to eq('$120.00')
    end

    it 'formats decimal values with two decimal places' do
      expect(helper.item_price(99.9)).to eq('$99.90')
    end
  end

  describe '#item_state_badge_class' do
    it 'returns expected class for known states' do
      expect(helper.item_state_badge_class('Brand New')).to eq('bg-green-100 text-green-700')
      expect(helper.item_state_badge_class('Like New')).to eq('bg-blue-100 text-blue-700')
      expect(helper.item_state_badge_class('Good')).to eq('bg-yellow-100 text-yellow-700')
    end

    it 'falls back to gray class for unknown states' do
      expect(helper.item_state_badge_class('Fair')).to eq('bg-gray-100 text-gray-600')
      expect(helper.item_state_badge_class(nil)).to eq('bg-gray-100 text-gray-600')
    end
  end

  describe '#user_display_name' do
    it 'joins first and last name when both exist' do
      user = User.new(first_name: 'Sam', last_name: 'Seller')
      expect(helper.user_display_name(user)).to eq('Sam Seller')
    end

    it 'strips blank parts and de-duplicates repeated names' do
      user = User.new(first_name: '  Sam ', last_name: 'Sam')
      expect(helper.user_display_name(user)).to eq('Sam')
    end
  end
end
