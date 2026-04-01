require 'rails_helper'

RSpec.describe MessagesHelper, type: :helper do
  describe '#chat_timestamp' do
    it 'formats UTC time in app time zone' do
      utc_time = Time.utc(2026, 4, 1, 4, 5, 0)

      expect(helper.chat_timestamp(utc_time)).to eq('12:05 PM')
    end

    it 'falls back to current time when nil is passed' do
      fixed_time = Time.zone.parse('2026-04-01 20:30:00')
      allow(Time).to receive(:current).and_return(fixed_time)

      expect(helper.chat_timestamp(nil)).to eq('08:30 PM')
    end
  end
end
