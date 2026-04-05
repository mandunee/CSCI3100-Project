class Item < ApplicationRecord

  include PgSearch::Model
  pg_search_scope :search_by_keyword, against: [:title, :description], using: {
    tsearch: {prefix: true},
    trigram: {threshold: 0.1}
  }
  
  belongs_to :user
  belongs_to :college
  has_many :chat_rooms, dependent: :destroy

  validates :title, presence: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
