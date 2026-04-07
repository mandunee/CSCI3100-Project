class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :college
  validates :first_name, :last_name, presence: true

  has_many :items
  has_many :messages

  has_many :buyer_chat_rooms, class_name: 'ChatRoom', foreign_key: 'buyer_id'
  has_many :seller_chat_rooms, class_name: 'ChatRoom', foreign_key: 'seller_id'

  after_update_commit :broadcast_status_change, if: :saved_change_to_online?

  def inbox_chat_rooms
    buyer_chat_rooms
      .or(seller_chat_rooms)
      .includes(:item, :buyer, :seller)
      .order(updated_at: :desc)
  end

  def total_unread_count
    buyer_chat_rooms.sum(:unread_count_buyer) + seller_chat_rooms.sum(:unread_count_seller)
  end

  private

  def broadcast_status_change
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{id}_status",
      target: "user_#{id}_status",
      partial: "users/status",
      locals: { user: self }
    )
  end
end
