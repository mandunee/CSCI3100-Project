class Message < ApplicationRecord
  CONTENT_MAX_LENGTH = 1000

  belongs_to :chat_room
  belongs_to :user
  validates :content, presence: true, length: { maximum: CONTENT_MAX_LENGTH }

  after_create_commit :increment_recipient_unread_count

  private

  def increment_recipient_unread_count
    recipient = user.id == chat_room.buyer_id ? chat_room.seller : chat_room.buyer
    chat_room.increment_unread_for!(recipient)
  end
end
