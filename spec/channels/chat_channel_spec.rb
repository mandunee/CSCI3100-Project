require 'rails_helper'

RSpec.describe ChatChannel, type: :channel do
  let(:college) { College.create!(name: 'Chat Channel College') }
  let(:buyer) { User.create!(first_name: 'Bob', last_name: 'Buyer', email: 'chat-channel-bob@example.com', password: 'password', college: college) }
  let(:seller) { User.create!(first_name: 'Sally', last_name: 'Seller', email: 'chat-channel-sally@example.com', password: 'password', college: college) }
  let(:outsider) { User.create!(first_name: 'Olivia', last_name: 'Outsider', email: 'chat-channel-olivia@example.com', password: 'password', college: college) }
  let(:item) { Item.create!(title: 'Test Item', description: 'A test item', price: 10.0, state: 'Like New', user: seller, college: college) }
  let(:chat_room) { ChatRoom.create!(item: item, buyer: buyer, seller: seller) }

  before do
    stub_connection current_user: buyer
  end

  it 'subscribes and marks viewing state for current user when participant' do
    expect(described_class).to receive(:mark_viewing!).with(chat_room.id.to_s, buyer.id)

    subscribe(chat_room_id: chat_room.id)

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_from("chat_room_#{chat_room.id}")
  end

  it 'rejects subscription when user is not a participant' do
    stub_connection current_user: outsider

    expect(described_class).not_to receive(:mark_viewing!)

    subscribe(chat_room_id: chat_room.id)

    expect(subscription).to be_rejected
  end

  it 'rejects subscription when chat room does not exist' do
    expect(described_class).not_to receive(:mark_viewing!)

    subscribe(chat_room_id: 99999)

    expect(subscription).to be_rejected
  end

  it 'clears viewing state on unsubscribe' do
    subscribe(chat_room_id: chat_room.id)

    expect(described_class).to receive(:unmark_viewing!).with(chat_room.id.to_s, buyer.id)

    unsubscribe
  end

  it 'clears viewing state when leave_room is performed' do
    subscribe(chat_room_id: chat_room.id)

    expect(described_class).to receive(:unmark_viewing!).with(chat_room.id.to_s, buyer.id)

    perform :leave_room
  end

  describe '.viewer_key' do
    it 'builds the redis key for viewing state' do
      expect(described_class.viewer_key('42', 7)).to eq('chat_room_42_viewer_7')
    end
  end

  describe '.user_viewing_room?' do
    it 'returns true when redis value is positive' do
      redis = instance_double(Redis)
      allow(described_class).to receive(:redis).and_return(redis)
      allow(redis).to receive(:get).and_return('1')

      expect(described_class.user_viewing_room?('42', 7)).to be(true)
    end

    it 'returns false when redis is unavailable' do
      redis = instance_double(Redis)
      allow(described_class).to receive(:redis).and_return(redis)
      allow(redis).to receive(:get).and_raise(Redis::CannotConnectError)

      expect(described_class.user_viewing_room?('42', 7)).to be(false)
    end
  end

  describe '.mark_viewing!' do
    it 'increments and sets expiry in redis' do
      redis = instance_double(Redis)
      allow(described_class).to receive(:redis).and_return(redis)

      expect(redis).to receive(:incr).with('chat_room_42_viewer_7')
      expect(redis).to receive(:expire).with('chat_room_42_viewer_7', 120)

      described_class.mark_viewing!('42', 7)
    end

    it 'swallows redis connection errors' do
      redis = instance_double(Redis)
      allow(described_class).to receive(:redis).and_return(redis)
      allow(redis).to receive(:incr).and_raise(Redis::CannotConnectError)

      expect { described_class.mark_viewing!('42', 7) }.not_to raise_error
    end
  end

  describe '.unmark_viewing!' do
    it 'deletes redis key when decrement reaches zero' do
      redis = instance_double(Redis)
      allow(described_class).to receive(:redis).and_return(redis)

      expect(redis).to receive(:decr).with('chat_room_42_viewer_7').and_return(0)
      expect(redis).to receive(:del).with('chat_room_42_viewer_7')

      described_class.unmark_viewing!('42', 7)
    end

    it 'swallows redis connection errors' do
      redis = instance_double(Redis)
      allow(described_class).to receive(:redis).and_return(redis)
      allow(redis).to receive(:decr).and_raise(Redis::CannotConnectError)

      expect { described_class.unmark_viewing!('42', 7) }.not_to raise_error
    end
  end
end
