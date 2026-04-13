class ExpireReservationsJob < ApplicationJob
  queue_as :default

  RESERVATION_WINDOW = 24.hours

  def perform
    expired_items = Item.where.not(reserved_at: nil)
                        .where("reserved_at < ?", RESERVATION_WINDOW.ago)

    expired_items.find_each do |item|
      attributes = { reserved_at: nil }
      attributes[:status] = "Available" if item.status == "Reserved"
      item.update!(attributes)
    end
  end
end
