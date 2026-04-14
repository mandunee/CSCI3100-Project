class User < ApplicationRecord
  NAME_MAX_LENGTH = 50
  EMAIL_MAX_LENGTH = 255

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :college
  belongs_to :hostel, optional: true
  validates :first_name, :last_name, presence: true, length: { maximum: NAME_MAX_LENGTH }
  validates :email, length: { maximum: EMAIL_MAX_LENGTH }
  validate :hostel_must_match_college_or_be_university_accommodation

  has_many :items, dependent: :destroy
  has_many :messages, dependent: :destroy

  has_many :buyer_chat_rooms, class_name: 'ChatRoom', foreign_key: 'buyer_id', dependent: :destroy
  has_many :seller_chat_rooms, class_name: 'ChatRoom', foreign_key: 'seller_id', dependent: :destroy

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

  def hostel_must_match_college_or_be_university_accommodation
    return if hostel.blank?
    return if hostel.college_id.blank?
    return if hostel.college_id == college_id

    errors.add(:hostel, "must belong to your college or be a university accommodation")
  end

  def broadcast_status_change
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{id}_status",
      target: "user_#{id}_status",
      partial: "users/status",
      locals: { user: self }
    )
  end
end
