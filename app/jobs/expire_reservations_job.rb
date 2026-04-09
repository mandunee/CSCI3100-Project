class ExpireReservationsJob < ApplicationJob
  queue_as :default

  RESERVATION_WINDOW = 24.hours

  def perform
    expired_items = Item.where.not(reserved_at: nil)
                        .where("reserved_at < ?", RESERVATION_WINDOW.ago)

    expired_items.find_each do |item|
      attributes = { reserved_at: nil }
      attributes[:state] = "available" if item.state.to_s.downcase == "reserved"
      item.update!(attributes)
    end
  end
end
