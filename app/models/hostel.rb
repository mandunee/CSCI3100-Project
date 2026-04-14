class Hostel < ApplicationRecord
  belongs_to :college, optional: true

  has_many :users, dependent: :nullify

  validates :name, presence: true, uniqueness: true
  validates :latitude, :longitude, presence: true, numericality: true

  scope :ordered, -> { order(:name) }

  def self.grouped_options_for_select(college_id: nil)
    grouped = {}

    if college_id.present?
      college = College.includes(:hostels).find_by(id: college_id)
      if college
        options = college.hostels.order(:name).pluck(:name, :id)
        grouped[college.name] = options if options.any?
      end
    end

    university_options = where(college_id: nil).order(:name).pluck(:name, :id)
    grouped["University Accommodations"] = university_options if university_options.any?

    grouped
  end
end
