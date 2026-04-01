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

  private

  def buyer_and_seller_must_be_different
    return if buyer_id.blank? || seller_id.blank?
    return unless buyer_id == seller_id

    errors.add(:buyer_id, 'must be different from seller')
  end
end
