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

  def unread_count_for(user)
    return unread_count_buyer if user.id == buyer_id
    return unread_count_seller if user.id == seller_id

    0
  end

  def increment_unread_for!(user)
    return increment!(:unread_count_buyer) if user.id == buyer_id
    return increment!(:unread_count_seller) if user.id == seller_id

    false
  end

  def mark_read_for!(user)
    if user.id == buyer_id
      update!(unread_count_buyer: 0)
    elsif user.id == seller_id
      update!(unread_count_seller: 0)
    end
  end

  private

  def buyer_and_seller_must_be_different
    return if buyer_id.blank? || seller_id.blank?
    return unless buyer_id == seller_id

    errors.add(:buyer_id, 'must be different from seller')
  end
end
