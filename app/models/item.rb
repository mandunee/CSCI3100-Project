class Item < ApplicationRecord
  belongs_to :user
  belongs_to :college
  has_many :chat_rooms, dependent: :destroy

  validates :title, presence: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
