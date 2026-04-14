class College < ApplicationRecord
  has_many :users
  has_many :hostels, dependent: :nullify
  validates :name, presence: true, uniqueness: true
end
