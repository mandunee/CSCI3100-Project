class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :college
  validates :first_name, :last_name, presence: true

  has_many :items
  has_many :messages

  has_many :buyer_chat_rooms, class_name: 'ChatRoom', foreign_key: 'buyer_id'
  has_many :seller_chat_rooms, class_name: 'ChatRoom', foreign_key: 'seller_id'

  after_update_commit -> { broadcast_replace_to "user_#{id}_status", target: "user_#{id}_status", partial: "users/status", locals: { user: self } }
end
