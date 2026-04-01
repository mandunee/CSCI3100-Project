require 'rails_helper'

RSpec.describe ChatChannel, type: :channel do
  it "successfully subscribes to a chat room" do
    subscribe(chat_room_id: 1)
    
    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_from("chat_room_1")
  end

  it "successfully subscribes to a different chat room" do
    subscribe(chat_room_id: 42)
    
    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_from("chat_room_42")
  end
end
