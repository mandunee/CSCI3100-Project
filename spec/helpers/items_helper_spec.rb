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
end
