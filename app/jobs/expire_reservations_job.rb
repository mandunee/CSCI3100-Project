class ExpireReservationsJob < ApplicationJob
  queue_as :default

  RESERVATION_WINDOW = 24.hours

  def perform
    expired_items = Item.where(status: "reserved")
                        .where("reserved_at < ?", RESERVATION_WINDOW.ago)

    expired_items.find_each do |item|
      item.update!(status: "available", reserved_at: nil)
    end
  end
end
