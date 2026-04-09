class ChatRoom < ApplicationRecord
  belongs_to :item
  belongs_to :buyer, class_name: 'User'
  belongs_to :seller, class_name: 'User'
  has_many :messages, dependent: :destroy

  validates :item_id, uniqueness: {
    scope: [ :buyer_id, :seller_id ],
    message: 'chat room already exists for this item and participants'
  }
  validate :buyer_and_seller_must_be_different

  def participant?(user)
    user.present? && (buyer_id == user.id || seller_id == user.id)
  end

  def unread_count_for(user)
    return unread_count_buyer if user.id == buyer_id
    return unread_count_seller if user.id == seller_id

    0
  end

  def increment_unread_for!(user)
    if user.id == buyer_id
      increment!(:unread_count_buyer)
      broadcast_unread_counts_for!(user)
      return true
    end

    if user.id == seller_id
      increment!(:unread_count_seller)
      broadcast_unread_counts_for!(user)
      return true
    end

    false
  end

  def mark_read_for!(user)
    if user.id == buyer_id
      update_columns(unread_count_buyer: 0)
      broadcast_unread_counts_for!(user)
    elsif user.id == seller_id
      update_columns(unread_count_seller: 0)
      broadcast_unread_counts_for!(user)
    end
  end

  def unread_total_target_for(user)
    "user_#{user.id}_unread_total"
  end

  def unread_badge_target_for(user)
    "chat_room_#{id}_unread_for_#{user.id}"
  end

  def inbox_panel_target_for(user)
    "user_#{user.id}_inbox_panel"
  end

  def broadcast_inbox_panel_for!(user)
    Turbo::StreamsChannel.broadcast_replace_to(
      unread_stream_name_for(user),
      target: inbox_panel_target_for(user),
      partial: "chat_rooms/inbox_panel",
      locals: { user: user, chat_rooms: user.inbox_chat_rooms }
    )
  end

  private

  def unread_stream_name_for(user)
    "user_#{user.id}_inbox_counts"
  end

  def broadcast_unread_counts_for!(user)
    Turbo::StreamsChannel.broadcast_replace_to(
      unread_stream_name_for(user),
      target: unread_total_target_for(user),
      partial: "chat_rooms/unread_total",
      locals: { user: user }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      unread_stream_name_for(user),
      target: unread_badge_target_for(user),
      partial: "chat_rooms/unread_badge",
      locals: { chat_room: self, user: user }
    )
  end

  def buyer_and_seller_must_be_different
    return if buyer_id.blank? || seller_id.blank?
    return unless buyer_id == seller_id

    errors.add(:buyer_id, 'must be different from seller')
  end
end
