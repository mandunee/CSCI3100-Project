class Message < ApplicationRecord
  belongs_to :chat_room
  belongs_to :user
  validates :content, presence: true

  after_create_commit :increment_recipient_unread_count

  private

  def increment_recipient_unread_count
    recipient = user.id == chat_room.buyer_id ? chat_room.seller : chat_room.buyer

    if ChatChannel.user_viewing_room?(chat_room.id, recipient.id)
      chat_room.mark_read_for!(recipient)
      return
    end

    chat_room.increment_unread_for!(recipient)
  end
end
