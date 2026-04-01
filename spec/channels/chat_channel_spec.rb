require 'rails_helper'

RSpec.describe ChatChannel, type: :channel do
  [1, 42].each do |chat_room_id|
    it "subscribes and streams from chat_room_#{chat_room_id}" do
      subscribe(chat_room_id: chat_room_id)

      expect(subscription).to be_confirmed
      expect(subscription).to have_stream_from("chat_room_#{chat_room_id}")
    end
  end

  it "uses the provided chat_room_id when subscribing" do
    subscribe(chat_room_id: 'abc-123')

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_from('chat_room_abc-123')
  end
end
