class ExpireReservationsJob < ApplicationJob
  queue_as :default

  RESERVATION_WINDOW = 24.hours
  LEGACY_RESERVED_STATE = "reserved".freeze
  DEFAULT_CONDITION_STATE = "Good".freeze

  def perform
    expired_items = Item.where.not(reserved_at: nil)
                        .where("reserved_at < ?", RESERVATION_WINDOW.ago)

    expired_items.find_each do |item|
      attributes = { reserved_at: nil }
      attributes[:status] = "available" if item.status == "reserved"
      if item.state.to_s.downcase == LEGACY_RESERVED_STATE
        attributes[:state] = DEFAULT_CONDITION_STATE
      end
      item.update!(attributes)
    end
  end
end
