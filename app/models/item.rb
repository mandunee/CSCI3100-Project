class Item < ApplicationRecord
  SEARCH_DICTIONARY_CACHE_KEY = "items:title_dictionary:v1".freeze
  TITLE_MAX_LENGTH = 100
  DESCRIPTION_MAX_LENGTH = 1000
  PRICE_MAX = 10_000
  VALID_STATES = ["Brand New", "Like New", "Good", "Fair"].freeze
  VALID_STATUSES = ["Available", "Reserved", "Sold"].freeze

  include PgSearch::Model
  pg_search_scope :search_by_keyword, against: [:title, :description], using: {
    tsearch: {prefix: true},
    trigram: {threshold: 0.1}
  }
  
  belongs_to :user
  belongs_to :college
  has_many :chat_rooms, dependent: :destroy
  has_many_attached :images
  before_validation :set_default_status, on: :create
  after_commit :clear_search_dictionary_cache
  after_update_commit :broadcast_chat_room_status_banner, if: :saved_change_to_status?

  validates :title, presence: true
  validates :title, length: { maximum: TITLE_MAX_LENGTH }
  validates :description, length: { maximum: DESCRIPTION_MAX_LENGTH }
  validates :state, presence: true, inclusion: { in: VALID_STATES }
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: PRICE_MAX }
  validates :status, inclusion: { in: VALID_STATUSES }, allow_nil: true
  validate :acceptable_images
  scope :with_public_location, -> { where(location_is_public: true) }
  scope :not_sold, -> { where.not(status: "Sold") }
 
  def self.suggest_keyword(query)
    normalized_query = query.to_s.downcase.strip
    return nil if normalized_query.blank?

    spell_checker = DidYouMean::SpellChecker.new(dictionary: title_dictionary)
    suggestion = spell_checker.correct(normalized_query).first

    return nil if suggestion.blank? || suggestion == normalized_query

    suggestion
  end

  def self.title_dictionary
    Rails.cache.fetch(SEARCH_DICTIONARY_CACHE_KEY, expires_in: 10.minutes) do
      Item.pluck(:title)
          .flat_map { |title| title.to_s.downcase.scan(/[a-z0-9]+/) }
          .uniq
    end
  end

  def acceptable_images
    return unless images.attached?

    images.each do |image|
      if image.byte_size > 5.megabytes
        errors.add(:images, "of '#{image.filename}' is too large (maximum is 5MB)")
      end

      acceptable_types = ["image/jpeg", "image/png", "image/webp", "image/gif"]
      unless acceptable_types.include?(image.content_type)
        errors.add(:images, "must be a JPEG, PNG, WEBP, or GIF")
      end
    end
  end

  private

  def clear_search_dictionary_cache
    Rails.cache.delete(SEARCH_DICTIONARY_CACHE_KEY)
  end

  def set_default_status
    self.status ||= "Available"
  end

  def broadcast_chat_room_status_banner
    Turbo::StreamsChannel.broadcast_replace_to(
      "item_#{id}_status",
      target: "item-status-badge",
      partial: "chat_rooms/item_status_banner",
      locals: { item: self }
    )
  end
end
